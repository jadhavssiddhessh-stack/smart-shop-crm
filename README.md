# Smart Shop CRM (Salesforce)

A retail CRM on Salesforce: product catalog, cart and checkout (LWC), order automation, stock deduction and delivery/payment tracking.

## Features
- **LWC Product Catalog:** real Salesforce data (Apex @wire), search, category filter, cart (+/-/remove), live stock
- **Checkout:** customer picker, Place Order creates Order (Pending) + Order Items; server-side price and stock validation
- **Automation:** on Order Confirmed, Delivery and Payment are auto-created (no duplicates)
- **Stock deduction:** on Confirm, stock reduced once (`Stock_Deducted__c` prevents double deduction); blocked if stock is low
- **Delivery:** Delivered updates Payment to Paid and Order payment status to Paid
- **Approval Process, Flows, Dashboards** for orders, payments, delivery

## Tech
Apex (triggers, controllers, services), LWC, SOQL (`WITH USER_MODE`), Flows, Approval Process, SFDX, VS Code

## Data model
Product, Category, Customer, Order, Order Item, Payment, Delivery

## Flow
Catalog -> Cart -> Place Order (Pending) -> Confirmed -> Stock deducted + Delivery + Payment created -> Delivered -> Payment Paid

## Testing
- 28 Apex tests, 100% passing
- Coverage: OrderStockService 100%, OrderTrigger 100%, ProductController 93%, OrderController 87%
- Positive, negative (low stock, empty cart, invalid qty), bulk (50 lines), no-duplicate and no-double-deduction tests

## Setup
1. `sf org login web`
2. `sf project deploy start`
3. Open the SmartShop app, Smart Shop Catalog tab

## Screenshots
(add here)