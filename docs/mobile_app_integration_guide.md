# Return Product System - Mobile App Integration Guide

## 📋 Overview

The return product system allows users to process both **customer returns** (products returned by customers) and **supplier returns** (products returned to suppliers). The system handles inventory management, contact balance updates, and provides flexibility for note-only returns.

## 🔄 Business Logic

### Return Types

#### 1. **Customer Return** (`customer_return`)

- **Scenario**: Customer returns products to the store
- **Balance Effect**: Decreases customer balance (store now owes customer money)
- **Inventory Effect**: Increases product quantities (items back in stock)
- **Example**: Customer returns $100 worth of products → Customer balance decreases by $100

#### 2. **Supplier Return** (`supplier_return`)

- **Scenario**: Store returns products to supplier
- **Balance Effect**: Increases supplier balance (supplier now owes store money)
- **Inventory Effect**: Decreases product quantities (items removed from stock)
- **Example**: Store returns $100 worth of products → Supplier balance increases by $100

### Processing Options

#### **Option 1: Product-Specific Return**

- User selects actual products with quantities
- System updates inventory automatically
- Creates detailed return record with product breakdown

#### **Option 2: Note-Only Return**

- User just enters total amount and notes
- No inventory changes
- Used for reference/documentation only

## 📱 Mobile App Requirements

### 1. **Return Creation Screen**

#### **Step 1: Return Type Selection**

┌─────────────────────────────┐
│ Select Return Type          │
├─────────────────────────────┤
│ ○ Customer Return           │
│   (Customer returning to us)│
│                            │
│ ○ Supplier Return          │
│   (We're returning to them) │
└─────────────────────────────┘

#### **Step 2: Contact Selection**

- **For Customer Return**: Show customer list
- **For Supplier Return**: Show supplier list
- Filter by store and contact type
- Display contact name, current balance, and phone

#### **Step 3: Return Method Selection**

┌─────────────────────────────┐
│ How to process return?      │
├─────────────────────────────┤
│ ○ Select Products           │
│   (Update inventory)        │
│                            │
│ ○ Note Only                 │
│   (No inventory changes)    │
└─────────────────────────────┘

#### **Step 4A: Product Selection** (if "Select Products" chosen)

- Product search/scan functionality
- For each product:
  - Product name (required)
  - Quantity (required, number input)
  - Unit price (required, currency input)
  - Auto-calculate: `total_price = quantity × unit_price`
- Show running total
- Allow multiple products

#### **Step 4B: Manual Entry** (if "Note Only" chosen)

- Total amount input (required, currency)
- Notes field (optional, text area)

#### **Step 5: Confirmation**

- Summary of return details
- Contact information
- Return type
- Total amount
- Product list (if applicable)
- Notes
- Confirm/Cancel buttons

### 2. **Return List Screen**

#### **Display Format**

┌─────────────────────────────────────────┐
│ Returns                                 │
├─────────────────────────────────────────┤
│ CR001 - Customer Return    $150.00      │
│ Ahmed Ali                               │
│ 3 products • Today 2:30 PM             │
├─────────────────────────────────────────┤
│ SR002 - Supplier Return    $89.50       │
│ Supply Co.                              │
│ Note only • Yesterday 11:15 AM          │
└─────────────────────────────────────────┘

#### **Filtering Options**

- By return type (Customer/Supplier/All)
- By date range
- By contact
- By amount range

### 3. **Return Details Screen**

#### **Information to Display**

- Return type badge
- Contact name and info
- Total amount
- Creation date
- Notes
- Product breakdown (if applicable):
  - Product name
  - Quantity
  - Unit price
  - Total price
- Edit notes button
- Delete return button (with confirmation)

### 4. **Contact Statement Integration**

Returns should appear in contact statements with:

- **Reference**: CR001 (Customer Return) or SR002 (Supplier Return)
- **Type**: "Return" with return type indicator
- **Amount**: Display actual amount
- **Balance Effect**: Show how it affected the balance
- **Date**: When the return was processed

## 🔗 API Endpoints

### **Base URL**: `/api/v1/returns`

#### **1. List Returns**

```http
GET /api/v1/returns
```

**Response:**

```json
{
  "returns": [
    {
      "id": 1,
      "return_type": "customer_return",
      "contact_id": 15,
      "contact_name": "Ahmed Ali",
      "total_amount": 150.00,
      "notes": "Defective items",
      "products_count": 3,
      "created_at": "2025-06-28T14:30:00.000000Z"
    }
  ]
}
```

#### **2. Create Return**

```http
POST /api/v1/returns
```

**Request Body:**

```json
{
  "return_type": "customer_return",
  "contact_id": 15,
  "total_amount": 150.00,
  "notes": "Customer complaint about quality",
  "products": [
    {
      "product_id": "60a7c8b4f1d2c3e4f5g6h7i8",
      "product_name": "Red T-Shirt",
      "quantity": 2,
      "unit_price": 25.00
    },
    {
      "product_id": "70b8d9c5g2e3d4f5g6h7i8j9",
      "product_name": "Blue Jeans",
      "quantity": 1,
      "unit_price": 100.00
    }
  ]
}
```

#### **3. Show Return Details**

```http
GET /api/v1/returns/{id}
```

#### **4. Update Return Notes**

```http
PUT /api/v1/returns/{id}
```

**Request Body:**

```json
{
  "notes": "Updated notes"
}
```

#### **5. Delete Return**

```http
DELETE /api/v1/returns/{id}
```

## 📊 UI/UX Considerations

### **Visual Indicators**

- **Customer Returns**: Green color scheme, "↩️" icon
- **Supplier Returns**: Blue color scheme, "↪️" icon
- **Note Only**: Gray badge indicator
- **With Products**: Product count badge

### **Validation Rules**

- Return type is required
- Contact must be selected
- Total amount must be positive
- If products selected:
  - Product name is required
  - Quantity must be positive
  - Unit price must be positive
- Notes are optional

### **Error Handling**

- Network errors
- Validation errors
- Contact not found
- Insufficient permissions
- Server errors

### **Confirmation Dialogs**

- Before creating return (show summary)
- Before deleting return (warn about balance/inventory reversion)
- When selecting products vs note-only

### **Offline Support** (Optional)

- Cache return data locally
- Sync when connection restored
- Show offline indicators

## 🔄 Data Synchronization

### **Real-time Updates**

- Contact balances
- Product quantities
- Return status changes

### **Conflict Resolution**

- Handle concurrent return processing
- Version control for updates
- Error recovery mechanisms

## 📈 Reporting Features

### **Return Analytics**

- Total returns by type
- Return trends over time
- Top returned products
- Return reasons analysis
- Financial impact summary

### **Export Options**

- PDF return receipts
- Excel reports
- Email notifications

This comprehensive guide provides everything needed to implement the return product system in your mobile app, ensuring consistency with the backend logic and providing a smooth user experience.
