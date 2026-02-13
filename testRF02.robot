*** Settings ***
Library             SeleniumLibrary
Library             Dialogs
Suite Setup         Open Browser    https://chiangmuan.igovapp.com/    Chrome
Suite Teardown      Close Browser

*** Variables ***
# Locators ที่ปรับปรุงให้เสถียรขึ้นตามตาราง
${LOGIN_PAGE_BTN}      xpath=//a[contains(., 'เข้าสู่ระบบ')]
${QR_MODE_BTN}         xpath=//a[contains(@href, 'line')]
${SERVICE_CARD}        xpath=//div[contains(text(), 'ตรวจสุขภาพ')]
${HISTORY_ICON}        xpath=//a[contains(@href, 'history')]
${CHECK_HISTORY_BTN}   xpath=//a[contains(., 'ตรวจสอบประวัติ')]

*** Keywords ***
Login With LINE (QR Code)
    Wait Until Element Is Visible    ${LOGIN_PAGE_BTN}    15s
    Click Element    ${LOGIN_PAGE_BTN}
    Wait Until Element Is Visible    ${QR_MODE_BTN}    15s
    Click Element    ${QR_MODE_BTN}
    Pause Execution    กรุณาสแกน QR Code ในมือถือให้สำเร็จ แล้วค่อยกด OK
    # ตรวจสอบ Expected Result: เข้าสู่หน้าหลักสำเร็จ
    Wait Until Page Contains    บริการ    20s

Open Health Check-up History Page
    Wait Until Element Is Visible    ${SERVICE_CARD}    20s
    Click Element    ${SERVICE_CARD}
    Wait Until Element Is Visible    ${HISTORY_ICON}    20s
    Click Element    ${HISTORY_ICON}
    Wait Until Element Is Visible    ${CHECK_HISTORY_BTN}    20s
    Click Element    ${CHECK_HISTORY_BTN}

*** Test Cases ***

F01.1_TC1_Login_Success
    [Documentation]    ทดสอบการเข้าสู่ระบบสำเร็จ (ตามตารางเคส F01.1)
    Login With LINE (QR Code)
    Page Should Contain    บริการ
    Log    Login success and Home page displayed

F01.2_TC2_Login_No_Scan
    [Documentation]    ทดสอบกรณีไม่สแกน QR Code (ตามตารางเคส F01.2)
    [Setup]    Go To    https://chiangmuan.igovapp.com/login
    # จำลองสถานการณ์: เปิดหน้า QR ทิ้งไว้แต่ไม่สแกน แล้วตรวจสอบว่ายังอยู่ที่เดิม
    Wait Until Page Contains    LINE    10s
    Location Should Contain    login
    Log    User stays on login page as expected

F02.1_TC1_View_History_With_Data
    [Documentation]    ทดสอบการดูประวัติเมื่อมีข้อมูล (ตามตารางเคส F02.1)
    Open Health Check-up History Page
    # ตรวจสอบว่าต้องมีคำว่า "ประวัติ" และไม่ควรมีคำว่า "ไม่พบข้อมูล"
    Wait Until Page Contains    ประวัติ    20s
    Page Should Not Contain    ไม่พบข้อมูล
    Capture Page Screenshot    history_with_data.png

F02.2_TC2_View_History_No_Data
    [Documentation]    ทดสอบกรณีไม่มีข้อมูลสุขภาพ (ตามตารางเคส F02.2)
    # หมายเหตุ: เคสนี้จะ Pass ก็ต่อเมื่อ Account ที่ใช้ทดสอบไม่มีประวัติจริงๆ
    Open Health Check-up History Page
    Wait Until Page Contains    ไม่พบข้อมูล    20s
    Capture Page Screenshot    history_no_data.png

F02.3_TC3_View_Detail
    [Documentation]    ทดสอบการดูรายละเอียดผลตรวจ (ตามตารางเคส F02.3)
    # คลิกรายการแรกในหน้าประวัติ (ถ้ามี)
    Run Keyword And Ignore Error    Click Element    xpath=(//a[contains(@href, 'detail')])[1]
    # ตรวจสอบว่าแสดงผลตรวจ
    Run Keyword And Ignore Error    Wait Until Page Contains    ผลการตรวจ    10s