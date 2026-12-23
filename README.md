# POS System - Salesforce DX Project

A Point of Sale (POS) system built with Salesforce Lightning Web Components (LWC) framework.

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [System Architecture](#system-architecture)
- [Component Structure](#component-structure)
- [Data Model](#data-model)
- [Apex Classes](#apex-classes)
- [LWC Components](#lwc-components)
- [User Flow](#user-flow)
- [Setup Instructions](#setup-instructions)
- [Development](#development)

---

## Architecture Overview

The POS system is built using a modern, component-based architecture leveraging Salesforce's Lightning Web Components framework. The system follows a three-step workflow: Customer Selection → Product Selection & Cart → Order Review & Payment.

### Key Features

- **Customer Management**: Search existing customers or create new ones
- **Product Catalog**: Browse and search products with images
- **Shopping Cart**: Add, remove, and update product quantities
- **Order Review**: Review order details with itemized list and totals
- **Payment Processing**: Multiple payment methods (Card, Cash, Bank Transfer)
- **Order Management**: Create and activate orders using Salesforce standard Order object
- **Real-time Search**: Instant search for customers and products
- **Responsive UI**: Modern, custom-styled interface

### Live Application

**Experience Site URL**: [https://tamarinda-dev-ed.my.site.com/service/s/](https://tamarinda-dev-ed.my.site.com/service/s/)

The POS system is available as a guest-accessible Experience Site. You can view and test the application using the link above.

---

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Lightning App Page                       │
│                      (posScreen)                             │
└───────────────────────┬─────────────────────────────────────┘
                        │
        ┌───────────────┴───────────────┐
        │                               │
┌───────▼──────────┐          ┌────────▼──────────┐
│ Customer         │          │ Product            │
│ Selection        │          │ Selection          │
│ Component        │          │ Component          │
└───────┬──────────┘          └────────┬──────────┘
        │                               │
        │                    ┌──────────▼──────────┐
        │                    │ Order Details       │
        │                    │ & Payment          │
        │                    │ Component          │
        │                    └──────────┬──────────┘
        │                               │
        └───────────────┬───────────────┘
                        │
        ┌───────────────▼───────────────┐
        │      Apex Controller Layer     │
        │      (POSController)           │
        └───────────────┬───────────────┘
                        │
        ┌───────────────▼───────────────┐
        │      Salesforce Objects        │
        │  Account | Product2 | Order   │
        └───────────────────────────────┘
```

### Architecture Layers

1. **Presentation Layer (LWC)**
   - User interface components
   - Event-driven communication
   - Client-side state management

2. **Business Logic Layer (Apex)**
   - Server-side operations
   - Data validation
   - Security enforcement

3. **Data Layer (Salesforce Objects)**
   - Standard objects: Account, Product2, Order, OrderItem, PricebookEntry
   - Custom field: Product_Image_URL__c

---

## Component Structure

### Directory Structure

```
force-app/main/default/
├── classes/
│   ├── POSController.cls                    # Main business logic
│   ├── POSController.cls-meta.xml
│   ├── POSProductImageUpdater.cls           # Product image utility
│   └── POSProductImageUpdater.cls-meta.xml
├── lwc/
│   ├── posScreen/                           # Main container component
│   │   ├── posScreen.js
│   │   ├── posScreen.html
│   │   ├── posScreen.css
│   │   └── posScreen.js-meta.xml
│   ├── posCustomerSelection/                # Customer selection screen
│   │   ├── posCustomerSelection.js
│   │   ├── posCustomerSelection.html
│   │   ├── posCustomerSelection.css
│   │   └── posCustomerSelection.js-meta.xml
│   ├── posProductSelection/                 # Product selection screen
│   │   ├── posProductSelection.js
│   │   ├── posProductSelection.html
│   │   ├── posProductSelection.css
│   │   └── posProductSelection.js-meta.xml
│   └── posOrderDetails/                     # Order review & payment screen
│       ├── posOrderDetails.js
│       ├── posOrderDetails.html
│       ├── posOrderDetails.css
│       └── posOrderDetails.js-meta.xml
├── objects/
│   └── Product2/
│       └── fields/
│           └── Product_Image_URL__c.field-meta.xml
├── permissionsets/
│   ├── POS_Guest_User_Access.permissionset-meta.xml
│   └── POS_Product_Image_Access.permissionset-meta.xml
└── csptrustedsites/
    └── Unsplash_Images.cspTrustedSite-meta.xml
```

---

## Data Model

### Standard Objects Used

1. **Account**
   - Stores customer information
   - Fields: Name, Phone, BillingStreet, BillingCity, BillingState, BillingPostalCode

2. **Product2**
   - Stores product information
   - Standard fields: Name, ProductCode, Description, IsActive
   - Custom field: `Product_Image_URL__c` (URL) - Stores product image URLs

3. **Order**
   - Stores order information
   - Fields: AccountId, EffectiveDate, Status, Pricebook2Id
   - Status flow: Draft → Activated

4. **OrderItem**
   - Stores order line items
   - Fields: OrderId, PricebookEntryId, Quantity, UnitPrice

5. **PricebookEntry**
   - Links products to pricebooks
   - Required for OrderItem creation

### Custom Fields

- **Product2.Product_Image_URL__c** (URL, 255 chars)
  - Stores product image URLs from external sources (e.g., Unsplash)
  - Used for displaying product images in the POS interface

---

## Apex Classes

### POSController

**Purpose**: Main controller for POS operations

**Security Model**: Uses `without sharing` to bypass sharing rules for guest users while still respecting field-level security through permission sets.

**Methods**:

| Method | Return Type | Description |
|--------|-------------|-------------|
| `searchCustomers(String searchTerm)` | `List<Account>` | Searches customers by name (cacheable) |
| `createCustomer(...)` | `Account` | Creates a new customer account |
| `getProducts(String searchTerm)` | `List<ProductWrapper>` | Retrieves products with optional search (cacheable). Returns ProductWrapper to bypass FLS restrictions for image URLs |
| `createOrder(String accountId, List<OrderItemWrapper> orderItems)` | `Order` | Creates order with order items in Draft status. Includes error handling for permission issues |
| `getOrderDetails(String orderId)` | `OrderDetailsWrapper` | Retrieves order details with order items for review |
| `processPayment(String orderId, String paymentMethod, String paymentDetails)` | `String` | Processes payment and activates order. Supports multiple payment methods |
| `initializeSampleProducts()` | `String` | Creates 10 sample products with prices and pricebook entries |
| `updateAllProductImages()` | `String` | Updates all product images using intelligent matching |

**Inner Classes**:
- `ProductWrapper`: Wrapper class for product data transfer that includes `imageUrl` as a plain string property (bypasses FLS)
- `OrderItemWrapper`: Wrapper class for order item data transfer
- `OrderDetailsWrapper`: Wrapper class for order details including order and order items

**Security**: Uses `without sharing` to allow guest user access while permission sets handle FLS

### POSProductImageUpdater

**Purpose**: Utility class for populating product images with intelligent keyword matching

**Security Model**: Uses `without sharing` to bypass FLS when updating product images.

**Methods**:

| Method | Return Type | Description |
|--------|-------------|-------------|
| `updateProductImages()` | `String` | Updates product images with intelligent keyword matching. Only updates products with blank image URLs |
| `updateAllProductImages()` | `String` | Updates all product images using intelligent keyword matching based on product names |

**Image Sources**: Uses Unsplash API URLs for product images. Images are intelligently matched based on product name keywords (e.g., "laptop" → laptop image, "phone" → phone image).

**Intelligent Matching**: The class includes a comprehensive keyword-to-image mapping for common product categories (electronics, peripherals, mobile devices, etc.) with fallback to default images.

---

## LWC Components

### posScreen (Main Container)

**Purpose**: Orchestrates the POS workflow

**Properties**:
- `currentStep` (tracked): 'customer' | 'products' | 'orderDetails'
- `selectedCustomer` (tracked): Selected customer object
- `currentOrderId` (tracked): Current order ID for order details screen

**Events Handled**:
- `customerselected`: Transitions to product selection
- `back`: Returns to previous step
- `ordercreated`: Transitions to order details screen
- `paymentcompleted`: Resets to customer selection after payment

**Exposed**: Yes (can be added to App Pages, Record Pages, Home Pages)

### posCustomerSelection

**Purpose**: Customer search and creation interface

**Features**:
- Real-time customer search
- Customer creation form
- Card-based customer selection UI

**Wire Adapters**:
- `@wire(searchCustomers)`: Reactive customer search

**Methods**:
- `handleSearchChange()`: Updates search term
- `handleCustomerSelect()`: Selects a customer
- `handleCreateCustomer()`: Creates new customer
- `handleShowCreateForm()`: Shows creation form
- `handleCancelCreate()`: Cancels creation

**Exposed**: No (internal component)

### posProductSelection

**Purpose**: Product browsing, cart management, and order creation

**Properties**:
- `@api customerId`: Selected customer ID
- `@api customerName`: Selected customer name
- `@track cart`: Shopping cart items
- `@track products`: Available products

**Wire Adapters**:
- `@wire(getProducts)`: Reactive product retrieval

**Computed Properties**:
- `cartTotal`: Calculates total cart value
- `cartItemCount`: Counts total items in cart
- `hasItemsInCart`: Boolean flag for cart state

**Methods**:
- `handleAddToCart()`: Adds product to cart
- `handleRemoveFromCart()`: Removes product from cart
- `handleQuantityChange()`: Updates item quantity
- `handleClearCart()`: Clears entire cart
- `handleCreateOrder()`: Creates order via Apex
- `handleInitializeProducts()`: Initializes sample products with prices

**Computed Properties**:
- `showInitializeButton`: Shows button when no products exist

**Exposed**: No (internal component)

### posOrderDetails

**Purpose**: Order review, details display, and payment processing

**Properties**:
- `@api orderId`: Order ID to display
- `@api customerId`: Customer ID
- `@api customerName`: Customer name
- `@track order`: Order object with details
- `@track orderItems`: List of order items
- `@track selectedPaymentMethod`: Selected payment method ('card', 'cash', 'transfer')
- `@track paymentDetails`: Payment form data

**Methods**:
- `loadOrderDetails()`: Loads order and order items from server
- `handlePaymentMethodChange()`: Updates selected payment method
- `handlePaymentFieldChange()`: Updates payment form fields
- `handleProcessPayment()`: Processes payment and activates order
- `handleBack()`: Returns to product selection

**Computed Properties**:
- `formattedOrderItems`: Order items with formatted prices
- `orderTotal`: Calculates subtotal
- `tax`: Calculates tax (10%)
- `finalTotal`: Calculates final total with tax
- `showCardPaymentFields`: Shows card payment form
- `showCashPaymentFields`: Shows cash payment info
- `showTransferPaymentFields`: Shows bank transfer form

**Payment Methods Supported**:
- Credit/Debit Card (with card details form)
- Cash (payment collection info)
- Bank Transfer (with account and reference fields)

**Exposed**: No (internal component)

---

## User Flow

```
1. User opens POS Screen
   │
   ├─> Customer Selection Screen
   │   ├─> Search for existing customer
   │   │   └─> Select customer from results
   │   │
   │   └─> Create new customer
   │       └─> Fill form → Create → Auto-select
   │
   ├─> Product Selection Screen
   │   ├─> Browse/Search products
   │   │   └─> Add products to cart
   │   │
   │   ├─> Manage cart
   │   │   ├─> Update quantities
   │   │   ├─> Remove items
   │   │   └─> View total
   │   │
   │   └─> Create Order
   │       └─> Order created (Draft) → Navigate to Order Details
   │
   └─> Order Details & Payment Screen
       ├─> Review order items and totals
       │   ├─> View itemized list
       │   ├─> View subtotal, tax, and final total
       │   └─> Verify order details
       │
       ├─> Select payment method
       │   ├─> Credit/Debit Card
       │   ├─> Cash
       │   └─> Bank Transfer
       │
       └─> Process Payment
           └─> Payment processed → Order activated → Return to customer selection
```

### Event Flow

```
posScreen (Container)
    │
    ├─> posCustomerSelection
    │   │
    │   └─> dispatches 'customerselected'
    │       └─> posScreen updates currentStep to 'products'
    │
    ├─> posProductSelection
    │   │
    │   ├─> dispatches 'back'
    │   │   └─> posScreen returns to customer selection
    │   │
    │   └─> dispatches 'ordercreated' (with orderId)
    │       └─> posScreen updates currentStep to 'orderDetails'
    │
    └─> posOrderDetails
        │
        ├─> dispatches 'back'
        │   └─> posScreen returns to product selection
        │
        └─> dispatches 'paymentcompleted'
            └─> posScreen resets to customer selection and shows success message
```

---

## Setup Instructions

### Accessing the Application

The POS system is deployed as an Experience Site and can be accessed at:

**🔗 [https://tamarinda-dev-ed.my.site.com/service/s/](https://tamarinda-dev-ed.my.site.com/service/s/)**

This URL provides guest user access to the POS system. Ensure that:
- The `POS_Guest_User_Access` permission set is assigned to the guest user
- CSP Trusted Site is configured for image display (see Configuration section below)

### Prerequisites

1. Salesforce org with API version 65.0+
2. Products with PricebookEntries in standard pricebook
3. Appropriate permissions for Account, Product2, Order objects

### Deployment Steps

1. **Deploy Custom Field**
   ```bash
   sfdx force:source:deploy -p force-app/main/default/objects/Product2
   ```

2. **Deploy Apex Classes**
   ```bash
   sfdx force:source:deploy -p force-app/main/default/classes
   ```

3. **Deploy LWC Components**
   ```bash
   sfdx force:source:deploy -p force-app/main/default/lwc
   ```

4. **Populate Product Images** (Optional)
   - Execute `POSProductImageUpdater.updateProductImages()` in Anonymous Apex or via Developer Console

5. **Add Component to Lightning Page**
   - Navigate to Setup → Lightning App Builder
   - Create or edit a Lightning App Page
   - Add `posScreen` component
   - Activate and assign to appropriate app

### Configuration

1. **Ensure Products have PricebookEntries**
   - Products must be added to Standard Pricebook
   - PricebookEntries must be active

2. **Set Field-Level Security**
   - Grant access to `Product_Image_URL__c` field for appropriate profiles
   - Permission set `POS_Product_Image_Access` is available for this purpose

3. **Configure Content Security Policy (CSP) for Images**
   - **Critical**: Product images will not display without this configuration
   - Navigate to **Setup** → **CSP Trusted Sites** (search in Quick Find)
   - Find **"Unsplash_Images"** in the list
   - Click **Edit**
   - Under **CSP Directives**, check **"img-src (Images)"**
   - Click **Save**
   - This allows the Experience Site to load images from `https://images.unsplash.com`

4. **Experience Site Configuration**
   - The `posScreen` component is configured for Experience Sites
   - Add the component to an Experience Site page via Experience Builder
   - Ensure guest user permissions are configured (see Guest User Setup below)

5. **Test Order Creation**
   - Verify Order object permissions
   - Ensure OrderItem creation is allowed

### Guest User Setup (Experience Sites)

For Experience Sites, guest users need specific permissions:

1. **Permission Set**: `POS_Guest_User_Access` has been created and deployed
   - Grants read access to Product2, Account, Order, OrderItem objects
   - Grants create access to Account, Order, OrderItem
   - Grants read access to Product_Image_URL__c field
   - Provides access to POSController and POSProductImageUpdater Apex classes

2. **Assign Permission Set to Guest User**:
   - Navigate to **Setup** → **Users** → **Profiles**
   - Find the Guest User Profile for your Experience Site
   - Or go to **Experience Workspaces** → Your Site → **Administration** → **Members**
   - Assign the `POS_Guest_User_Access` permission set to the guest user

3. **Verify CSP Configuration**:
   - Ensure CSP Trusted Site is configured (see step 3 above)
   - Images will not display if CSP is not properly configured

---

## Development

### Project Configuration

- **API Version**: 65.0
- **Framework**: Lightning Web Components
- **Language**: JavaScript (ES6+), Apex

### Development Commands

```bash
# Lint code
npm run lint

# Format code
npm run prettier

# Run tests
npm run test

# Deploy to org (using source path)
sf project deploy start --source-dir force-app/main/default

# Deploy to org (using package.xml manifest)
sf project deploy start --manifest manifest/package.xml
```

### Quick Deployment

For quick deployment of all POS system components, use the included `package.xml`:

```bash
# Deploy all POS components using manifest
sf project deploy start --manifest manifest/package.xml
```

The `manifest/package.xml` file includes:
- All Apex classes (POSController, POSProductImageUpdater)
- All Lightning Web Components (posScreen, posCustomerSelection, posProductSelection, posOrderDetails)
- Custom field (Product_Image_URL__c)
- Layout (Product2-Product Layout)
- Permission sets (POS_Guest_User_Access, POS_Product_Image_Access)
- CSP Trusted Site (Unsplash_Images)

### Code Standards

- ESLint configuration for LWC
- Prettier for code formatting
- Apex code follows Salesforce best practices
- Security: Controllers use `without sharing` for guest user access, with permission sets handling FLS

---

## Architecture Updates Log

### Version 1.5.0 (Accessibility & Automation Improvements)
- ✅ Added accessibility attributes (aria-label, title, data-testid) to all interactive elements
- ✅ Enhanced components for better browser automation support
- ✅ Created SHADOW_DOM_SOLUTION.md documentation
- ✅ Updated package.xml manifest for easy deployment
- ✅ Improved keyboard navigation support

### Version 1.4.0 (Order Details & Payment Processing)
- ✅ Added third screen for order review and payment processing
- ✅ Created `posOrderDetails` LWC component with order item display
- ✅ Implemented payment method selection (Card, Cash, Bank Transfer)
- ✅ Added payment form fields for card payments
- ✅ Added `getOrderDetails()` method to retrieve order with items
- ✅ Added `processPayment()` method to process payments and activate orders
- ✅ Modified `createOrder()` to keep orders in Draft status until payment
- ✅ Updated workflow to: Customer → Products → Order Details & Payment
- ✅ Added tax calculation (10%) in order details
- ✅ Enhanced order summary with subtotal, tax, and final total

### Version 1.3.0 (CSP & Image Display Fixes)
- ✅ Fixed Content Security Policy (CSP) blocking for product images
- ✅ Created CSP Trusted Site for Unsplash images (`Unsplash_Images`)
- ✅ Changed controllers to `without sharing` to bypass sharing rules for guest users
- ✅ Implemented `ProductWrapper` class to bypass FLS restrictions for image URLs
- ✅ Updated `getProducts()` to return `ProductWrapper` instead of `Product2` directly
- ✅ Updated LWC component to use `imageUrl` from wrapper
- ✅ Created `POS_Guest_User_Access` permission set for Experience Site guest users
- ✅ Configured `posScreen` component for Experience Sites (`lightningCommunity__Page`, `lightningCommunity__Default`)
- ✅ Enhanced `POSProductImageUpdater` with intelligent image matching based on product keywords
- ✅ Added `updateAllProductImages()` method for bulk image updates

### Version 1.2.0 (Experience Site Support)
- ✅ Added Experience Site support for `posScreen` component
- ✅ Created guest user permission set with necessary object and field permissions
- ✅ Updated component metadata to expose to Experience Sites

### Version 1.1.0 (Permission & Error Handling Updates)
- ✅ Fixed FLS (Field-Level Security) issues with Product_Image_URL__c field
- ✅ Added graceful error handling for inaccessible fields
- ✅ Implemented `initializeSampleProducts()` method to create sample products with prices
- ✅ Added "Initialize Sample Products" button in UI when no products exist
- ✅ Improved error messages in toast notifications
- ✅ Enhanced error handling in createOrder method
- ✅ Updated product queries to handle FLS gracefully

### Version 1.0.0 (Initial Release)
- ✅ Created Product custom field (Product_Image_URL__c)
- ✅ Implemented POSController Apex class
- ✅ Implemented POSProductImageUpdater utility class
- ✅ Created posScreen main container component
- ✅ Created posCustomerSelection component
- ✅ Created posProductSelection component
- ✅ Implemented two-step workflow (Customer → Products)
- ✅ Integrated with standard Order object
- ✅ Added product image support with Unsplash URLs

---

## Browser Automation & Shadow DOM

### Shadow DOM Limitations

Lightning Web Components use Shadow DOM, which can make browser automation challenging. For detailed information on Shadow DOM limitations and solutions, see:

**📄 [SHADOW_DOM_SOLUTION.md](./SHADOW_DOM_SOLUTION.md)**

This document covers:
- Why Shadow DOM cannot be disabled in LWC
- Solutions for browser automation (Playwright, Puppeteer, etc.)
- Accessibility improvements implemented
- Best practices for testing LWC components

### Accessibility Improvements

All POS components have been enhanced with:
- `aria-label` attributes for screen readers and automation
- `title` attributes for tooltips
- `data-testid` attributes for test identification
- Proper `role` attributes where applicable

These improvements make components more accessible, though some automation tools may still require Shadow DOM support.

---

## Troubleshooting

### Product Images Not Displaying

If product images are not showing in the POS interface, check the following:

1. **CSP Trusted Site Configuration** (Most Common Issue)
   - Verify that the CSP Trusted Site `Unsplash_Images` is active
   - Ensure `img-src (Images)` directive is checked in the CSP Trusted Site settings
   - Location: **Setup** → **CSP Trusted Sites** → Edit `Unsplash_Images`
   - **Browser Console**: Check for CSP errors like "Refused to load the image... because it violates the following Content Security Policy directive"

2. **Product Image URLs**
   - Verify products have `Product_Image_URL__c` field populated
   - Use the "Update Product Images" button in the POS interface
   - Or execute `POSProductImageUpdater.updateAllProductImages()` in Anonymous Apex

3. **Field-Level Security**
   - Ensure the permission set `POS_Guest_User_Access` is assigned to guest users
   - Verify `Product_Image_URL__c` has read access in the permission set
   - The `ProductWrapper` approach should bypass FLS, but permission set is still required

4. **Browser Console Errors**
   - Open browser developer tools (F12)
   - Check Console tab for CSP violations or network errors
   - Check Network tab to see if image requests are being blocked

### Guest User Access Issues

If guest users cannot access the POS system:

1. **Permission Set Assignment**
   - Verify `POS_Guest_User_Access` is assigned to the Experience Site guest user
   - Check: **Experience Workspaces** → Your Site → **Administration** → **Members**

2. **Object Permissions**
   - Verify guest user has read access to Product2, Account objects
   - Verify guest user has create access to Account, Order, OrderItem objects

3. **Apex Class Access**
   - Ensure `POSController` and `POSProductImageUpdater` are accessible in the permission set

### Order Creation Failures

If orders are not being created:

1. **PricebookEntry Check**
   - Verify products have active PricebookEntries in the Standard Pricebook
   - Use "Initialize Sample Products" button if needed

2. **Order Permissions**
   - Verify guest user has create access to Order and OrderItem objects
   - Note: Guest users cannot edit standard objects, only create them

---

## How Do You Plan to Deploy Your Changes?

Do you want to deploy a set of changes, or create a self-contained application? Choose a [development model](https://developer.salesforce.com/tools/vscode/en/user-guide/development-models).

## Configure Your Salesforce DX Project

The `sfdx-project.json` file contains useful configuration information for your project. See [Salesforce DX Project Configuration](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_ws_config.htm) in the _Salesforce DX Developer Guide_ for details about this file.

## Read All About It

- [Salesforce Extensions Documentation](https://developer.salesforce.com/tools/vscode/)
- [Salesforce CLI Setup Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/sfdx_setup_intro.htm)
- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_intro.htm)
- [Salesforce CLI Command Reference](https://developer.salesforce.com/docs/atlas.en-us.sfdx_cli_reference.meta/sfdx_cli_reference/cli_reference.htm)
