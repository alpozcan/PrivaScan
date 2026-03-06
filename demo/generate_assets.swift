#!/usr/bin/env swift
// Generates demo assets for PrivaScan — realistic privacy audit scenario
import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

let demoDir = URL(fileURLWithPath: CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath)

let colorSpace = CGColorSpaceCreateDeviceRGB()

// MARK: - Helpers

func savePNG(_ image: CGImage, to filename: String) {
    let url = demoDir.appendingPathComponent(filename) as CFURL
    guard let dest = CGImageDestinationCreateWithURL(url, UTType.png.identifier as CFString, 1, nil) else {
        print("Failed: \(filename)")
        return
    }
    CGImageDestinationAddImage(dest, image, nil)
    CGImageDestinationFinalize(dest)
    print("Created \(filename)")
}

func makeContext(width: Int, height: Int) -> CGContext? {
    CGContext(
        data: nil, width: width, height: height,
        bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )
}

func drawText(_ text: String, in ctx: CGContext, rect: CGRect, fontSize: CGFloat, bold: Bool = false) {
    let fontName = bold ? "Helvetica-Bold" : "Helvetica"
    let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
    let attributes: [CFString: Any] = [
        kCTFontAttributeName: font,
        kCTForegroundColorFromContextAttributeName: true
    ]
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    let attrString = CFAttributedStringCreate(nil, text as CFString, attributes as CFDictionary)!
    let framesetter = CTFramesetterCreateWithAttributedString(attrString)
    let ctxHeight = CGFloat(ctx.height)
    let flippedRect = CGRect(
        x: rect.origin.x,
        y: ctxHeight - rect.origin.y - rect.height,
        width: rect.width,
        height: rect.height
    )
    let path = CGPath(rect: flippedRect, transform: nil)
    let frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(0, 0), path, nil)
    CTFrameDraw(frame, ctx)
}

func drawLine(in ctx: CGContext, from: CGPoint, to: CGPoint, color: CGColor = CGColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1)) {
    ctx.setStrokeColor(color)
    ctx.setLineWidth(1)
    ctx.move(to: from)
    ctx.addLine(to: to)
    ctx.strokePath()
}

// MARK: - 1. Medical intake form (scanned image)

func createMedicalForm() {
    let width = 850, height = 1100
    guard let ctx = makeContext(width: width, height: height) else { return }

    // Slightly off-white background (like a scan)
    ctx.setFillColor(CGColor(red: 0.98, green: 0.97, blue: 0.96, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))

    // Header bar
    ctx.setFillColor(CGColor(red: 0.15, green: 0.35, blue: 0.60, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: 80))

    // White text on header
    let headerFont = CTFontCreateWithName("Helvetica-Bold" as CFString, 28, nil)
    let headerAttrs: [CFString: Any] = [
        kCTFontAttributeName: headerFont,
        kCTForegroundColorFromContextAttributeName: true
    ]
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    let headerStr = CFAttributedStringCreate(nil, "BAYVIEW MEDICAL CENTER" as CFString, headerAttrs as CFDictionary)!
    let headerLine = CTLineCreateWithAttributedString(headerStr)
    ctx.textPosition = CGPoint(x: 50, y: CGFloat(height) - 55)
    CTLineDraw(headerLine, ctx)

    let subFont = CTFontCreateWithName("Helvetica" as CFString, 14, nil)
    let subAttrs: [CFString: Any] = [kCTFontAttributeName: subFont, kCTForegroundColorFromContextAttributeName: true]
    let subStr = CFAttributedStringCreate(nil, "Patient Intake Form - CONFIDENTIAL" as CFString, subAttrs as CFDictionary)!
    let subLine = CTLineCreateWithAttributedString(subStr)
    ctx.textPosition = CGPoint(x: 50, y: CGFloat(height) - 75)
    CTLineDraw(subLine, ctx)

    // Form content
    let formText = """
    Patient Information

    Full Name: Sarah Mitchell Johnson
    Date of Birth: 04/15/1988
    Social Security Number: 478-33-9921
    Gender: Female

    Address: 2847 Oakridge Drive, Apt 12B
    City: Portland    State: OR    Zip: 97205
    Phone: (503) 847-2291
    Email: sarah.m.johnson@gmail.com

    Emergency Contact: David Johnson (Spouse)
    Emergency Phone: (503) 847-2290

    Insurance Information

    Provider: Blue Cross Blue Shield
    Policy Number: BCB-9928-4471-SS
    Group Number: GRP-88421
    Member ID: SMJ-048815

    Medical History

    Current Medications:
    - Lisinopril 10mg (daily) - hypertension
    - Sertraline 50mg (daily) - anxiety/depression
    - Albuterol inhaler (as needed) - asthma

    Allergies: Penicillin (severe), Sulfa drugs (moderate)

    Previous Surgeries:
    - Appendectomy (2015)
    - ACL repair, right knee (2019)

    Primary Care Physician: Dr. Robert Chen
    Referring Physician: Dr. Maria Santos

    Reason for Visit: Recurring chest pain and shortness of breath
    during physical activity. Episodes increasing in frequency
    over past 3 weeks.

    Patient Signature: Sarah M. Johnson
    Date: March 4, 2026
    """
    drawText(formText, in: ctx,
             rect: CGRect(x: 50, y: 100, width: 750, height: 950), fontSize: 15)

    // Horizontal divider lines
    let h = CGFloat(height)
    drawLine(in: ctx, from: CGPoint(x: 50, y: h - 310), to: CGPoint(x: 800, y: h - 310))
    drawLine(in: ctx, from: CGPoint(x: 50, y: h - 520), to: CGPoint(x: 800, y: h - 520))

    if let image = ctx.makeImage() {
        savePNG(image, to: "medical_intake_form.png")
    }
}

// MARK: - 2. Tax document / W-2 (scanned image)

func createTaxDocument() {
    let width = 900, height = 700
    guard let ctx = makeContext(width: width, height: height) else { return }

    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))

    // Border
    ctx.setStrokeColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    ctx.setLineWidth(2)
    ctx.stroke(CGRect(x: 20, y: 20, width: 860, height: 660))

    // Title area
    drawText("Form W-2   Wage and Tax Statement   2025", in: ctx,
             rect: CGRect(x: 30, y: 30, width: 840, height: 40), fontSize: 20, bold: true)

    drawText("Department of the Treasury - Internal Revenue Service", in: ctx,
             rect: CGRect(x: 30, y: 70, width: 840, height: 25), fontSize: 12)

    // Divider
    drawLine(in: ctx, from: CGPoint(x: 20, y: CGFloat(height) - 100), to: CGPoint(x: 880, y: CGFloat(height) - 100))

    let w2Content = """
    a  Employee's social security number        b  Employer identification number (EIN)
       478-33-9921                                  91-2847553

    c  Employer's name, address, and ZIP code
       Cascade Technology Solutions, Inc.
       1200 NW Marshall Street, Suite 400
       Portland, OR 97209

    e  Employee's name                           f  Employee's address
       Sarah Mitchell Johnson                       2847 Oakridge Drive, Apt 12B
                                                    Portland, OR 97205

    1  Wages, tips, other compensation    2  Federal income tax withheld
       $94,250.00                            $18,127.44

    3  Social security wages              4  Social security tax withheld
       $94,250.00                            $5,843.50

    5  Medicare wages and tips             6  Medicare tax withheld
       $94,250.00                            $1,366.63

    12a  Code DD  $8,940.00   (Employer-sponsored health coverage)
    12b  Code W   $3,200.00   (HSA employer contribution)

    13  [X] Retirement plan

    State: OR    State wages: $94,250.00    State tax withheld: $8,482.50
    """
    drawText(w2Content, in: ctx,
             rect: CGRect(x: 40, y: 105, width: 820, height: 560), fontSize: 14)

    if let image = ctx.makeImage() {
        savePNG(image, to: "tax_w2_2025.png")
    }
}

// MARK: - 3. Multi-page contract PDF

func createContractPDF() {
    let url = demoDir.appendingPathComponent("employment_contract.pdf") as CFURL
    let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)

    guard let pdf = CGContext(url, mediaBox: nil, nil) else {
        print("Failed to create PDF context")
        return
    }

    func drawPDFText(_ text: String, x: CGFloat, y: CGFloat, fontSize: CGFloat = 12, bold: Bool = false) {
        let fontName = bold ? "Helvetica-Bold" : "Helvetica"
        let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
        let attributes: [CFString: Any] = [
            kCTFontAttributeName: font,
            kCTForegroundColorFromContextAttributeName: true
        ]
        pdf.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
        let attrString = CFAttributedStringCreate(nil, text as CFString, attributes as CFDictionary)!
        let line = CTLineCreateWithAttributedString(attrString)
        pdf.textPosition = CGPoint(x: x, y: y)
        CTLineDraw(line, pdf)
    }

    func drawPDFBlock(_ text: String, rect: CGRect, fontSize: CGFloat = 12, bold: Bool = false) {
        let fontName = bold ? "Helvetica-Bold" : "Helvetica"
        let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
        let attributes: [CFString: Any] = [
            kCTFontAttributeName: font,
            kCTForegroundColorFromContextAttributeName: true
        ]
        pdf.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
        let attrString = CFAttributedStringCreate(nil, text as CFString, attributes as CFDictionary)!
        let framesetter = CTFramesetterCreateWithAttributedString(attrString)
        let path = CGPath(rect: rect, transform: nil)
        let frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(0, 0), path, nil)
        CTFrameDraw(frame, pdf)
    }

    // Page 1 - Contract header and terms
    var mediaBox = pageRect
    pdf.beginPage(mediaBox: &mediaBox)
    pdf.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    pdf.fill(pageRect)

    drawPDFText("EMPLOYMENT AGREEMENT", x: 180, y: 740, fontSize: 20, bold: true)
    drawPDFText("CONFIDENTIAL", x: 255, y: 718, fontSize: 14, bold: true)

    drawPDFBlock("""
    This Employment Agreement ("Agreement") is entered into as of January 15, 2026, \
    by and between Cascade Technology Solutions, Inc., a corporation organized under \
    the laws of the State of Oregon ("Company"), and Sarah Mitchell Johnson ("Employee").

    1. POSITION AND DUTIES
    Employee shall serve as Senior Software Engineer, reporting to the Director of \
    Engineering. Employee's primary work location shall be 1200 NW Marshall Street, \
    Suite 400, Portland, OR 97209.

    2. COMPENSATION
    2.1 Base Salary: $94,250.00 per annum, paid bi-weekly.
    2.2 Signing Bonus: $15,000.00, payable within 30 days of start date.
    2.3 Annual Bonus: Up to 15% of base salary, based on performance metrics.
    2.4 Equity: 12,000 stock options vesting over 4 years with a 1-year cliff.

    3. BENEFITS
    3.1 Health insurance (medical, dental, vision) effective on start date.
    3.2 401(k) with 4% employer match.
    3.3 Health Savings Account with $3,200 annual employer contribution.
    3.4 20 days paid time off, plus 10 company holidays.

    4. CONFIDENTIALITY
    Employee agrees to maintain strict confidentiality of all proprietary information, \
    trade secrets, client data, and business strategies of the Company. This obligation \
    survives termination of employment.

    5. NON-COMPETE
    For a period of 12 months following termination, Employee shall not engage in \
    competing business activities within a 50-mile radius of the Company's offices.
    """, rect: CGRect(x: 72, y: 120, width: 468, height: 580), fontSize: 11)

    drawPDFText("Page 1 of 3", x: 280, y: 50, fontSize: 10)
    pdf.endPage()

    // Page 2 - More terms
    pdf.beginPage(mediaBox: &mediaBox)
    pdf.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    pdf.fill(pageRect)

    drawPDFBlock("""
    6. INTELLECTUAL PROPERTY
    All work product, inventions, and innovations created during employment shall be \
    the exclusive property of the Company. Employee assigns all rights, title, and \
    interest in such work product to the Company.

    7. TERMINATION
    7.1 Either party may terminate this Agreement with 30 days written notice.
    7.2 The Company may terminate immediately for cause, including but not limited to: \
    breach of confidentiality, gross misconduct, or conviction of a felony.
    7.3 Upon termination without cause, Employee shall receive 3 months severance pay.

    8. DISPUTE RESOLUTION
    Any disputes arising from this Agreement shall be resolved through binding \
    arbitration in Portland, Oregon, in accordance with the rules of the American \
    Arbitration Association.

    9. EMPLOYEE REPRESENTATIONS
    Employee represents and warrants that:
    9.1 Employee is not bound by any non-compete or confidentiality agreement that \
    would prevent the performance of duties under this Agreement.
    9.2 All information provided during the hiring process is true and accurate.

    10. DIRECT DEPOSIT AUTHORIZATION
    Employee authorizes direct deposit to:
    Bank: First National Bank of Oregon
    Routing Number: 323-074-881
    Account Number: 4471-8829-5503
    Account Type: Checking

    11. EMERGENCY CONTACT
    Name: David Johnson (Spouse)
    Phone: (503) 847-2290
    Address: 2847 Oakridge Drive, Apt 12B, Portland, OR 97205
    """, rect: CGRect(x: 72, y: 120, width: 468, height: 640), fontSize: 11)

    drawPDFText("Page 2 of 3", x: 280, y: 50, fontSize: 10)
    pdf.endPage()

    // Page 3 - Signatures
    pdf.beginPage(mediaBox: &mediaBox)
    pdf.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    pdf.fill(pageRect)

    drawPDFBlock("""
    12. GOVERNING LAW
    This Agreement shall be governed by the laws of the State of Oregon.

    13. ENTIRE AGREEMENT
    This Agreement constitutes the entire agreement between the parties and supersedes \
    all prior negotiations, representations, and agreements.


    IN WITNESS WHEREOF, the parties have executed this Agreement as of the date first \
    written above.


    EMPLOYER:
    Cascade Technology Solutions, Inc.

    Signature: James R. Morrison
    Name: James R. Morrison
    Title: Chief Executive Officer
    Date: January 15, 2026
    EIN: 91-2847553


    EMPLOYEE:

    Signature: Sarah M. Johnson
    Name: Sarah Mitchell Johnson
    SSN: XXX-XX-9921
    Date: January 15, 2026
    """, rect: CGRect(x: 72, y: 280, width: 468, height: 480), fontSize: 11)

    drawPDFText("Page 3 of 3", x: 280, y: 50, fontSize: 10)
    pdf.endPage()

    pdf.closePDF()
    print("Created employment_contract.pdf")
}

// MARK: - 4. Bank statement (scanned image)

func createBankStatement() {
    let width = 850, height = 1100
    guard let ctx = makeContext(width: width, height: height) else { return }

    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))

    // Bank logo area
    ctx.setFillColor(CGColor(red: 0.0, green: 0.30, blue: 0.15, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: 90))

    let headerFont = CTFontCreateWithName("Helvetica-Bold" as CFString, 30, nil)
    let headerAttrs: [CFString: Any] = [
        kCTFontAttributeName: headerFont,
        kCTForegroundColorFromContextAttributeName: true
    ]
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    let headerStr = CFAttributedStringCreate(nil, "FIRST NATIONAL BANK OF OREGON" as CFString, headerAttrs as CFDictionary)!
    let headerLine = CTLineCreateWithAttributedString(headerStr)
    ctx.textPosition = CGPoint(x: 50, y: CGFloat(height) - 60)
    CTLineDraw(headerLine, ctx)

    let stmtText = """
    MONTHLY STATEMENT
    Statement Period: February 1 - February 28, 2026
    Statement Date: March 1, 2026

    Account Holder: Sarah Mitchell Johnson
    Account Number: ****-****-5503
    Account Type: Checking
    Routing Number: 323-074-881

    ACCOUNT SUMMARY
    Beginning Balance:                    $12,847.33
    Total Deposits:                       +$7,912.50
    Total Withdrawals:                    -$6,428.91
    Ending Balance:                       $14,330.92

    TRANSACTION DETAIL

    Date        Description                         Amount        Balance
    02/01       Cascade Tech - Payroll Deposit      +$3,628.85    $16,476.18
    02/03       Whole Foods Market #1042            -$187.43      $16,288.75
    02/05       Rent Payment - Oakridge Apts        -$2,100.00    $14,188.75
    02/07       Transfer to Savings ****8847        -$500.00      $13,688.75
    02/08       Comcast Internet                    -$89.99       $13,598.76
    02/10       Amazon.com AMZN.COM/BILL            -$234.56      $13,364.20
    02/12       Starbucks #14923                    -$12.75       $13,351.45
    02/14       Cascade Tech - Payroll Deposit      +$3,628.85    $16,980.30
    02/15       Blue Cross Premium                  -$445.00      $16,535.30
    02/17       PGE Electric                        -$142.18      $16,393.12
    02/18       Target T-2847                       -$67.34       $16,325.78
    02/20       Dr. Robert Chen - Copay             -$35.00       $16,290.78
    02/22       Fred Meyer Fuel #882                -$54.20       $16,236.58
    02/24       Netflix.com                         -$15.49       $16,221.09
    02/25       Transfer to HSA ****2210            -$200.00      $16,021.09
    02/26       Verizon Wireless                    -$98.44       $15,922.65
    02/27       Student Loan - Navient              -$346.53      $15,576.12
    02/28       Cascade Tech - Expense Reimburse    +$654.80      $16,230.92

    IMPORTANT: Review all transactions. Report unauthorized activity
    within 60 days by calling (800) 555-0188.
    """
    drawText(stmtText, in: ctx,
             rect: CGRect(x: 50, y: 110, width: 750, height: 950), fontSize: 13)

    if let image = ctx.makeImage() {
        savePNG(image, to: "bank_statement.png")
    }
}

// MARK: - Run all

createMedicalForm()
createTaxDocument()
createContractPDF()
createBankStatement()
print("\nAll demo assets created in: \(demoDir.path)")
