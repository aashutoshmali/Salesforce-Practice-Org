import { LightningElement, track } from 'lwc';
import searchAccounts from '@salesforce/apex/AccountSearchController.searchAccounts';

export default class AccountSearch extends LightningElement {

    @track name = '';
    @track industry = '';
    @track rating = '';
    @track accounts;
    @track error;
    @track selectedAccountId;

    columns = [
        {label: 'Name', 
         fieldName: 'accountLink', type: 'url',
          typeAttributes: {
          label: { fieldName: 'Name' },
            target: '_blank'
        }
        },

        { label: 'Industry', fieldName: 'Industry' },
        { label: 'Rating', fieldName: 'Rating' },
        
        {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View', name: 'view' },
                { label: 'Edit', name: 'edit' }
            ]
        }
    }

    ];

    handleChange(event) {
        const field = event.target.dataset.id;
        this[field] = event.target.value;
    }

    handleSearch() {
    searchAccounts({ name: this.name, industry: this.industry, rating: this.rating })
        .then(result => {
            if(result === undefined || result.length === 0) {
                this.error = 'No Accounts Found';
                this.accounts = undefined;
                return;
            }
            this.accounts = result.map(acc => ({
                ...acc,
                accountLink: `/lightning/r/Account/${acc.Id}/view`
            }));
            this.error = undefined;
            
            this.name = '';
            this.industry = '';
            this.rating = '';

        })
        .catch(error => {
            this.error = error.body.message;
            this.accounts = undefined;
        });
}

handleRowAction(event) {
    const actionName = event.detail.action.name;
    const row = event.detail.row;

    switch (actionName) {
        case 'view':
            window.open(`/lightning/r/Account/${row.Id}/view`, '_blank');
            break;
        case 'edit':
            this.selectedAccountId = row.Id;
            break;
        default:
            break;
    }
}


handleEditSuccess() {
        this.selectedAccountId = null;
        this.handleSearch(); 
    }

    handleCancelEdit() {
        this.selectedAccountId = null;
    }
}