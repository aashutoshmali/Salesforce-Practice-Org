public with sharing class AccountSearchController {
    @AuraEnabled(cacheable=true)
    public static List<Account> searchAccounts(String name, String industry, String rating) {
        // Validate inputs
        if (String.isBlank(name) || String.isBlank(industry) || String.isBlank(rating)) {
            throw new AuraHandledException('All fields (Name, Industry, Rating) are required.');
        }

        String nameFilter = '%' + name + '%';
        String industryFilter = '%' + industry + '%';
        String ratingFilter = '%' + rating + '%';

        return [
            SELECT Id, Name, Industry, Rating
            FROM Account
            WHERE Name LIKE :nameFilter
              AND Industry LIKE :industryFilter
              AND Rating LIKE :ratingFilter
            LIMIT 50
        ];
    }
}