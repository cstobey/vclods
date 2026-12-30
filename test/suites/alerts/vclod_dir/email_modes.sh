echo this row is mailed inline | EMAIL_EXT_INLINE_REPORT=1 EMAIL_EXT_SUBJECT=inline_report vclod_operation email_inline.email
cat "$NT_CAPTURE_DIR/mail.inline_report"
echo this row is mailed as an attachment | SUPPORT_EMAIL=support@example.invalid EMAIL_EXT_FILE="$NT_CAPTURE_DIR/email_ext_file" vclod_operation attached_report.email
cat "$NT_CAPTURE_DIR/mail.attached_report"
echo this row has its own message | EMAIL_EXT_SUBJECT=custom_body EMAIL_EXT_MSG_BODY='see the attachment from $base_filename, $((1+1)) pages' vclod_operation email_body.email
grep -A1 BODY "$NT_CAPTURE_DIR/mail.custom_body"
: | vclod_operation email_empty.email
