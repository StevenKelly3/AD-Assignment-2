*** Settings ***
Documentation       COM397 Bank Customer Onboarding

#=== NOTE === for each "### TODO- ", do not remove these lines.

Library             RPA.Browser.Selenium       ## used for web automation
### TODO-01
Library    String
Library    OperatingSystem
Library    RPA.Netsuite
Library    RPA.Robocorp.WorkItems
Library    Collections
Library    RPA.RobotLogListener
Library    RPA.Desktop
Library    RPA.Windows
Library    RPA.Tables
Library    html_tables.py
Library    RPA.Tables
Library    RPA.Smartsheet
Library    RPA.FileSystem
Library    RPA.Archive

*** Variables ***
${url}                              https://com397bankdemo.z16.web.core.windows.net/

### TODO-02
${post_code_re}    ^[A-Za-z]{1,2}\\d{1,2} \\d[A-Za-z]{2}$    ## Post Code Regular Expression

# Locators
${bank_manager_login_button}        xpath://html/body/div/div/div[2]/div/div[1]/div[2]/button

${add_customer_button}              xpath://html/body/div/div/div[2]/div/div[1]/button[1]
${add_customer_form_first_name}     xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[1]/input
${add_customer_form_last_name}      xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[2]/input
${add_customer_form_post_code}      xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[3]/input
${add_customer_form_submit}         xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/button

### TODO-03
${open_account_button}              xpath://html/body/div/div/div[2]/div/div[1]/button[2]
${open_account_customer_select}     xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[1]/select
${open_account_currency_select}     xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/div[2]/select
${open_account_process}             xpath://html/body/div/div/div[2]/div/div[2]/div/div/form/button


### TODO-04
${customers_button}                 xpath://html/body/div/div/div[2]/div/div[1]/button[3]
${customer_list_table}              xpath://html/body/div/div/div[2]/div/div[2]/div/div/table

&{accepted_customers}    &{EMPTY}

## Other Variables
#${OUTPUT_DIR}    


*** Tasks ***
Customer Onboarding
    Bank Manager Login
    Onboard Customers
    # Zip Agreement Documents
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
    ${customer_file}=    Get File    bank-new-customers/new-customers.csv    # Opens the new customer file
    @{customers}=    Split To Lines    ${customer_file}   # Splits the file into separate lines

    # Remove the first line (column headers) from the list of customers
    @{customer_data}=    Get Slice From List    ${customers}    1    # Start from index 1 (second line)

    @{accepted_customers}=    Create List

    FOR    ${customer}    IN    @{customer_data}
        @{fields}=    Split String    ${customer}    separator=,
        # Create a new dictionary for each customer
        ${customer_dict}=    Create Dictionary    first_name=${fields}[0]    last_name=${fields}[1]    post_code=${fields}[2]    currency=${fields}[3]
        # Append the customer dictionary to the list
        Append To List    ${accepted_customers}    ${customer_dict}
    END

    ##FOR    ${customer_}    IN    @{accepted_customers}

      ##  Log To Console    ${customer_}

    ##END

    #${discard}=    Remove From List    ${customers}    0

    Create File    ${OUTPUT DIR}/invalid.txt    List of customers with missing data\n

    ### TODO-06
    FOR    ${customer_dict}    IN    @{accepted_customers}
        ${first_name}=    Get From Dictionary    ${customer_dict}    first_name
        ${last_name}=    Get From Dictionary    ${customer_dict}    last_name
        ${post_code}=    Get From Dictionary    ${customer_dict}    post_code
        ${currency}=    Get From Dictionary    ${customer_dict}    currency

        # Call the Add Customer keyword with the extracted values
        Log To Console    ${first_name}
        Log To Console    ${last_name}
        Log To Console    ${post_code}
        Add Customer    ${first_name}    ${last_name}    ${post_code}    ${currency}
    END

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

        Log To Console    PC SUCCESS

        Wait Until Page Contains Element    ${add_customer_form_first_name}

        Input Text    ${add_customer_form_first_name}    ${first_name}
        Input Text    ${add_customer_form_last_name}    ${last_name}
        Input Text    ${add_customer_form_post_code}    ${post_code}

        Log To Console    ENTRY SUCCESS

        Click Element    ${add_customer_form_submit}

        ${message}=    Handle Alert

        Open Account    ${first_name}    ${last_name}    ${currency}



    ELSE 

		### TODO-08

        Log To Console    Invalid Post Code ${post_code}

        Append To File    ${OUTPUT_DIR}/invalid.txt    ${first_name},${last_name},${post_code}
        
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

    ${message}=    Handle Alert

    Click Element    ${customers_button}

    ${html_tables}=    Get HTML Table
    ${table}=    Read Table From Html    ${html_tables}
    ${dimensions}=    Get Table Dimensions    ${table}

    FOR    ${row}    IN    @{table}
        ${row_out}=    Convert To String    ${row}
        @{row_split}=    Split String    ${row_out}    ,
        Log To Console    ${row_out}
        Log To Console    ${row_split}[3]
        
    END

    #${account_number}=    ${row_split}[3]
    #Log To Console    ${account_number}
   # @{acc_no_string}    Convert To String    ${row_split}[3]
   # @{ac_no}=     Split String    ${acc_no_string}    :
   # Log To Console    @{ac_no}

   @{ac_no}=    Create List    ${row_split}[3]

    # A credit agreement is created for every new customer
    Create File    agreements/${first_name}_${last_name}_${ac_no}[0]_credit_agreement.txt
    Append To File
    ...    agreements/${first_name}_${last_name}_${ac_no}[0]_credit_agreement.txt
    ...    Business Terms and Conditions for account: ${ac_no}[0]

	
    # An additional foreign exchange agreement is created for every new customer
    # whose account is in Dollars or Rupees
    IF    $currency == 'Dollar' or $currency == 'Rupee'
		Create File    FX_agreements/${first_name}_${last_name}_${ac_no}[0]_FX_credit_agreement.txt
        Append To File
        ...    FX_agreements/${first_name}_${last_name}_${ac_no}[0]_FX_credit_agreement.txt
        ...    Business Terms and Conditions for account: ${ac_no}[0]
    END

Get HTML Table
    Wait Until Page Contains Element    ${customer_list_table}
    ${html_tables}=    Get Element Attribute    ${customer_list_table}    outerHTML
    RETURN    ${html_tables}

Zip Agreement Documents
	### TODO-11
    ${source_dir}=    Set Value    agreements
    ${target_dir}=    Set Value    agreements-zip

    ${files}=    Find Files    ${source_dir}/*.txt
    #FOR    ${f}    IN    @{files}
     #   Copy Files    ${f}    ${target_dir}
    #END

    ${new_files}=    Find Files    ${source_dir}/*.txt
    @{zip_contents}=    List Archive    output/output.zip

Generate Report
    # Click on "Customers" button
    Click Element    ${customers_button}
    
	### TODO-12

     Capture Element Screenshot    ${customer_list_table}     table.png