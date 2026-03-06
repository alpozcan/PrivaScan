# PrivaScan Demo — Privacy Audit
# Run: vhs demo/demo.tape

Output demo/demo.gif
Set Theme "Catppuccin Mocha"
Set FontSize 14
Set Width 1200
Set Height 800
Set Padding 20
Set TypingSpeed 40ms

# Start Claude Code in the project directory
Type "cd ~/Development/PrivaScan && claude --dangerously-skip-permissions"
Enter
Sleep 8s

# The main demo prompt
Type "Scan all files in demo/ for personal information. Use the right tool for each file type (OCR for images, PDF extraction for PDFs). Cross-reference what you find across documents and give me a privacy risk report."
Sleep 1s
Enter

# Wait for Claude to process all 4 files
Sleep 60s

# Follow-up prompt
Type "Do the bank account numbers in the employment contract match the bank statement? What could someone do with the combined information from all 4 documents?"
Sleep 1s
Enter

# Wait for response
Sleep 30s

# Exit
Type "/exit"
Enter
Sleep 2s
