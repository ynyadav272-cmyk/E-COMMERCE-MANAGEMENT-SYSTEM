// JavaScript to interact with POS component in Shadow DOM
// This will be executed in browser console

// Function to find and click "Create New Customer" button
function findAndClickCreateCustomer() {
    // Find all lightning-card elements (POS component is inside one)
    const cards = document.querySelectorAll('lightning-card');
    for (let card of cards) {
        const shadowRoot = card.shadowRoot;
        if (shadowRoot) {
            // Look for c-pos-screen or c-pos-customer-selection
            const posScreen = shadowRoot.querySelector('c-pos-screen, c-pos-customer-selection');
            if (posScreen) {
                const posShadow = posScreen.shadowRoot;
                if (posShadow) {
                    // Find the "Create New Customer" button
                    const buttons = posShadow.querySelectorAll('lightning-button');
                    for (let btn of buttons) {
                        const btnShadow = btn.shadowRoot;
                        if (btnShadow) {
                            const button = btnShadow.querySelector('button');
                            if (button && button.textContent.includes('Create New Customer')) {
                                button.click();
                                return true;
                            }
                        }
                    }
                }
            }
        }
    }
    return false;
}

// Try to find POS component by searching for text content
function findPOSComponent() {
    // Search for elements containing "Point of Sale System" or "Select Customer"
    const allElements = document.querySelectorAll('*');
    for (let el of allElements) {
        if (el.shadowRoot) {
            const text = el.shadowRoot.textContent || '';
            if (text.includes('Point of Sale System') || text.includes('Select Customer')) {
                console.log('Found POS component:', el);
                // Try to find buttons in this shadow root
                const buttons = el.shadowRoot.querySelectorAll('lightning-button, button');
                console.log('Found buttons:', buttons.length);
                return el;
            }
        }
    }
    return null;
}

// Execute
console.log('Searching for POS component...');
const posComp = findPOSComponent();
if (posComp) {
    console.log('POS component found!');
    findAndClickCreateCustomer();
} else {
    console.log('POS component not found via text search');
    findAndClickCreateCustomer();
}
