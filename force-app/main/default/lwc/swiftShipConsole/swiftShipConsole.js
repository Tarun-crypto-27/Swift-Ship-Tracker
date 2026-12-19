import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { refreshApex } from '@salesforce/apex';
import recentParcels from '@salesforce/apex/SwiftShipConsoleController.recentParcels';
const COLUMNS = [
    { label: 'Tracking ID', fieldName: 'Parcel_ID__c', type: 'button', typeAttributes: { label: { fieldName: 'Parcel_ID__c' }, name: 'open', variant: 'base' } },
    { label: 'Status', fieldName: 'Status__c' },
    { label: 'Location', fieldName: 'Current_Location__c' },
    { label: 'ETA', fieldName: 'Estimated_Delivery_Date__c', type: 'date-local' },
    { label: 'Weight (kg)', fieldName: 'Weight__c', type: 'number' }
];
export default class SwiftShipConsole extends NavigationMixin(LightningElement) {
    rows = []; query = ''; columns = COLUMNS; error; loading = true; wiredResult;
    @wire(recentParcels) load(result) {
        this.wiredResult = result;
        this.loading = false;
        if (result.data) { this.rows = result.data; this.error = undefined; }
        else if (result.error) { this.rows = []; this.error = 'Unable to load parcels. Check your Swift Ship permission set.'; }
    }
    get filtered() {
        const q = this.query.trim().toLowerCase();
        return this.rows.filter(r => [r.Parcel_ID__c, r.Status__c, r.Current_Location__c].some(v => (v || '').toLowerCase().includes(q)));
    }
    get total() { return this.rows.length; }
    get inTransit() { return this.rows.filter(r => ['Dispatched','In Transit','Out for Delivery'].includes(r.Status__c)).length; }
    get delivered() { return this.rows.filter(r => r.Status__c === 'Delivered').length; }
    filter(event) { this.query = event.target.value || ''; }
    async reload() { this.loading = true; try { await refreshApex(this.wiredResult); } catch(e) { this.error = 'Refresh failed.'; } finally { this.loading = false; } }
    openNew() { this[NavigationMixin.Navigate]({type:'standard__objectPage',attributes:{objectApiName:'Parcel__c',actionName:'new'}}); }
    open(event) { this[NavigationMixin.Navigate]({type:'standard__recordPage',attributes:{recordId:event.detail.row.Id,objectApiName:'Parcel__c',actionName:'view'}}); }
}
