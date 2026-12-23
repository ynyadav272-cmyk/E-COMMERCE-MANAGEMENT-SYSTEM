// This script would be executed in browser console to interact with POS component
// Finding the POS component and creating a customer

// Look for the "Create New Customer" button in the POS component
const posComponent = document.querySelector('c-pos-screen, c-pos-customer-selection');
if (posComponent) {
    const createButton = posComponent.shadowRoot?.querySelector('lightning-button[label="Create New Customer"]');
    if (createButton) {
        createButton.click();
    }
}
