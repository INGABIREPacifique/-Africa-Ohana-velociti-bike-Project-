# Salesforce Flow Test Plan & Results

## Test Date: 2026-06-04
## Authenticated Org: velociti-bike (ALI)
## Test User: pacifiqueingabire222.30001e5a4baf@agentforce.com (ID: 005g5000006Xo2bAAC)

---

## ACTIVE FLOWS TO TEST

### 1. Case_SLA_Date_Assignment (RecordBeforeSave on Case Create)
**Expected Behavior:**
- When Case is created with Type = "Warranty Claim", SLA_Date__c should be TODAY() + 5 days
- When Case is created with Type = "Complaint", SLA_Date__c should be TODAY() + 3 days  
- When Case is created with Type = "Repair / Maintenance", SLA_Date__c should be TODAY() + 7 days
- When Case is created with Type = "General Inquiry", SLA_Date__c should be TODAY() + 2 days
- Default (other types), SLA_Date__c should be TODAY() + 1 day

**Test Records to Create:**
- Case 1: Type = "Warranty Claim" → Check SLA_Date__c = TODAY() + 5
- Case 2: Type = "Complaint" → Check SLA_Date__c = TODAY() + 3

---

### 2. LEAD_ASSIGNMENT_FLOW (RecordAfterSave on Lead Create)
**Expected Behavior:**
- When Lead is created with LeadSource="Web", BikeInterest__c filled, and Sales_Rep__r set, Lead OwnerId should be assigned to Sales_Rep

**Test Records to Create:**
- Lead 1: LeadSource="Web", BikeInterest__c="Electric Bike X1", Sales_Rep set to current user

---

### 3. Lead_Assignment_and_Follow_Up (RecordAfterSave on Lead Create)
**Expected Behavior:**
- When Lead is created with OwnerId set, creates a Task (Follow up with Lead) and sends email to broker

**Test Records to Create:**
- Lead 2: OwnerId set → Check Task created with subject "Follow up with Lead"

---

### 4. AUTO_POPULATE_EMPLOYEE_PERFORMANCE_1 (RecordAfterSave on Case Update)
**Expected Behavior:**
- When Case is updated, looks up closed cases for the owner and creates/updates Employee_Performance__c record
- Increments Cases_Closed__c count

**Test Records to Create:**
- Case 3: Create and verify Employee_Performance__c record is created/updated

---

### 5. Bike_Inventory_Stock_Update_Flow (RecordAfterSave on Opportunity Create/Update)
**Expected Behavior:**
- When Opportunity StageName="Closed Won" and Bike_Model_Interested__c is set, decrements Bike_Inventory__c Stock_Quantity__c by 1

**Test Records to Create:**
- Bike_Inventory 1: Create with Stock_Quantity__c = 10
- Opportunity 1: Create with StageName="Closed Won", reference Bike_Inventory → Check stock decremented to 9

---

## TEST RESULTS

