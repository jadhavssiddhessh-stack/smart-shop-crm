
import { LightningElement, wire } from 'lwc';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import { refreshApex } from '@salesforce/apex';

import getProducts from '@salesforce/apex/ProductController.getProducts';

import placeOrder from '@salesforce/apex/OrderController.placeOrder';


export default class SmartShopProductCatalog extends LightningElement {

    searchKey = '';
    selectedCategory = 'All';

    cart = [];
    products = [];

    error;

    isLoading = true;
    isPlacing = false;

    customerId;
    wiredResult;


    // Load Products
    @wire(getProducts)
    wiredProducts(result) {

        this.wiredResult = result;

        const { data, error } = result;

        if (data) {

            this.products = data;
            this.error = undefined;

        } else if (error) {

            this.error = error;
            this.products = [];

        }

        this.isLoading = false;
    }


    // Error Handling
    get hasError() {
        return !!this.error;
    }

    get errorMessage() {

        return this.error?.body?.message ||
            'Products load karta ale nahit.';
    }


    // Category Options
    get categoryOptions() {

        const cats = [
            ...new Set(this.products.map(p => p.category))
        ];

        return ['All', ...cats].map(c => ({
            label: c,
            value: c
        }));
    }


    // Filter Products
    get productsWithStock() {

        const key = this.searchKey.toLowerCase();

        return this.products

            .filter(p =>
                this.selectedCategory === 'All' ||
                p.category === this.selectedCategory
            )

            .filter(p =>
                p.name.toLowerCase().includes(key)
            )

            .map(p => {

                const inCart = this.cart.find(
                    c => c.id === p.id
                );

                const available =
                    p.stock - (inCart ? inCart.quantity : 0);

                return {
                    ...p,

                    hasImage: !!p.image,

                    stockLabel: available > 0
                        ? `In Stock (${available})`
                        : 'Out of Stock',

                    isOutOfStock: available <= 0
                };
            });
    }


    // Cart Items
    get cartItems() {

        return this.cart.map(c => ({
            ...c,
            lineTotal: c.price * c.quantity
        }));
    }


    get isCartEmpty() {
        return this.cart.length === 0;
    }


    get isPlaceDisabled() {

        return this.isCartEmpty ||
            !this.customerId ||
            this.isPlacing;
    }


    get cartCount() {

        return this.cart.reduce(
            (sum, i) => sum + i.quantity,
            0
        );
    }


    get cartTotal() {

        return this.cart.reduce(
            (sum, i) => sum + i.price * i.quantity,
            0
        );
    }


    // Search
    handleSearch(event) {

        this.searchKey = event.target.value;
    }


    // Category Change
    handleCategoryChange(event) {

        this.selectedCategory = event.detail.value;
    }


    // Customer Selection
    handleCustomerChange(event) {

        this.customerId = event.detail.recordId;
    }


    // Add To Cart
    handleAddToCart(event) {

        const id = event.target.dataset.id;

        const product = this.products.find(
            p => p.id === id
        );

        if (!product) return;

        const existing = this.cart.find(
            c => c.id === id
        );

        if (existing) {

            if (existing.quantity >= product.stock) {
                return;
            }

            this.cart = this.cart.map(c =>
                c.id === id
                    ? {
                        ...c,
                        quantity: c.quantity + 1
                    }
                    : c
            );

        } else {

            this.cart = [
                ...this.cart,
                {
                    id,
                    name: product.name,
                    price: product.price,
                    quantity: 1
                }
            ];
        }
    }


    // Increase Quantity
    handleIncrease(event) {

        const id = event.currentTarget.dataset.id;

        const product = this.products.find(
            p => p.id === id
        );

        if (!product) return;

        this.cart = this.cart.map(c =>
            c.id === id && c.quantity < product.stock
                ? {
                    ...c,
                    quantity: c.quantity + 1
                }
                : c
        );
    }


    // Decrease Quantity
    handleDecrease(event) {

        const id = event.currentTarget.dataset.id;

        this.cart = this.cart

            .map(c =>
                c.id === id
                    ? {
                        ...c,
                        quantity: c.quantity - 1
                    }
                    : c
            )

            .filter(c => c.quantity > 0);
    }


    // Remove Product
    handleRemove(event) {

        const id = event.currentTarget.dataset.id;

        this.cart = this.cart.filter(
            c => c.id !== id
        );
    }


    // Place Order
    async handlePlaceOrder() {

        if (!this.customerId) {

            this.showToast(
                'Customer Required',
                'Please select a customer.',
                'error'
            );

            return;
        }

        if (this.cart.length === 0) {

            this.showToast(
                'Empty Cart',
                'Please add products to cart.',
                'error'
            );

            return;
        }

        this.isPlacing = true;

        try {

            // Convert Cart into JSON
            const lines = this.cart.map(c => ({

                productId: c.id,

                quantity: c.quantity

            }));

            const linesJson = JSON.stringify(lines);

            // Call Apex
            const orderId = await placeOrder({

                customerId: this.customerId,

                linesJson: linesJson

            });

            // Success Message
            this.showToast(
                'Order Placed Successfully',
                'Order created. Order ID: ' + orderId,
                'success'
            );

            // Clear Cart
            this.cart = [];

            // Refresh Product Data
            await refreshApex(this.wiredResult);

        } catch (e) {

            this.showToast(
                'Order Failed',
                e?.body?.message || 'Something went wrong.',
                'error'
            );

        } finally {

            this.isPlacing = false;
        }
    }


    // Toast Message
    showToast(title, message, variant) {

        this.dispatchEvent(

            new ShowToastEvent({

                title: title,

                message: message,

                variant: variant

            })
        );
    }
}
