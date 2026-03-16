*** Settings ***
Documentation       COM397 Bank Customer Onboarding

#=== NOTE === for each "### TODO- ", do not remove these lines.

Library             RPA.Browser.Selenium
### TODO-01


*** Variables ***
${url}                              https://com397bankdemo.z16.web.core.windows.net/

### TODO-02
${post_code_re}                     

# Locators
${bank_manager_login_button}        xpath://html/body/div/div/div[2]/div/div[1]/div[2]/button

${add_customer_button}              xpath://html/body/div/div/div[2]/div/div[1]/button[1]
${add_customer_form_first_name}     xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[1]/input
${add_customer_form_last_name}      xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[2]/input
${add_customer_form_post_code}      xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[3]/input
${add_customer_form_submit}         xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/button

### TODO-03
${open_account_button}              
${open_account_customer_select}     
${open_account_currency_select}     
${open_account_process}             

### TODO-04
${customers_button}                 
${customer_list_table}              


*** Tasks ***
Customer Onboarding
    Bank Manager Login
    Onboard Customers
    Zip Agreement Documents
    Generate Report
    Log    Customer Onboarding Complete


*** Keywords ***
Bank Manager Login
    Open Browser    ${url}    browser=firefox

    # Wait and Click "Bank Manager Login" Button
    Wait Until Page Contains Element    ${bank_manager_login_button}
    Click Element    ${bank_manager_login_button}

Onboard Customers

    ### TODO-05

    @{customers}=    Split To Lines    ${customer_file}
    ${discard}=    Remove From List    ${customers}    0

    Create File    ${OUTPUT DIR}/invalid.txt    List of customers with missing data\n

    ### TODO-06
	

Add Customer
    [Arguments]    ${first_name}    ${last_name}    ${post_code}    ${currency}

    # Wait and Click "Add Customer" Button
    Wait Until Page Contains Element    ${add_customer_button}
    Click Element    ${add_customer_button}

    ${valid_post_code}=    Run Keyword And Return Status
    ...    Should Match Regexp
    ...    ${post_code}
    ...    ${post_code_re}

    IF    ${valid_post_code} == ${True}

        ### TODO-07
		
    ELSE

		### TODO-08
        
    END

Open Account
    [Arguments]    ${first_name}    ${last_name}    ${currency}

    # Click "Open Account" button
    Click Element    ${open_account_button}

    # Wait for List box
    Wait Until Page Contains Element    ${open_account_customer_select}
    Select From List By Label
    ...    ${open_account_customer_select}
    ...    ${first_name} ${last_name}
    Select From List By Label
    ...    ${open_account_currency_select}
    ...    ${currency}
    Click Element    ${open_account_process}

	### TODO-09

    # A credit agreement is created for every new customer
    Create File    agreements/${first_name}_${last_name}_${ac_no}[0]_credit_agreement.txt
    Append To File
    ...    agreements/${first_name}_${last_name}_${ac_no}[0]_credit_agreement.txt
    ...    Business Terms and Conditions for account: ${ac_no}[0]

	
    # An additional foreign exchange agreement is created for every new customer
    # whose account is in Dollars or Rupees
    IF    $currency == 'Dollar' or $currency == 'Rupee'
		### TODO-10
    END

Zip Agreement Documents
	### TODO-11


Generate Report
    # Click on "Customers" button
    Click Element    ${customers_button}

	### TODO-12
