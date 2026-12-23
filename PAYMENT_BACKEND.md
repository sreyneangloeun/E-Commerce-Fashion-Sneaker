# ABA PayWay sandbox — what the app expects from your server

Official docs: https://developer.payway.com.kh  (register a sandbox account to receive your
sandbox Merchant ID and API key by email; sandbox base URL
https://sandbox.payway.com.kh/sandbox/api/{merchant_api_name}/ , sandbox portal:
https://sandbox.payway.com.kh/login).

PayWay requests are signed with merchant keys, and the result must be verified server-side
(PayWay push-back/callback or its transaction-check API). Therefore the keys live ONLY on your
backend. The Flutter app calls two endpoints on that backend (this contract is defined by this
project, not by ABA) and never marks anything paid by itself.

Build with `--dart-define=PAYMENT_BACKEND_URL=https://your-server`

POST /payments/aba/create
  body:  {"orderId":"ORD-10301","amount":12.5,"currency":"USD","customerName":"...","customerEmail":"..."}
  reply: {"tranId":"abc123","qrString":"<KHQR/payment string, optional>","checkoutUrl":"<https url, optional>","expiresAt":"<ISO time, optional>"}
  Your server creates the PayWay transaction (using its signed request) and returns what to show.

GET /payments/aba/status/{tranId}
  reply: {"status":"pending|processing|paid|failed|cancelled"}
  Return "paid" ONLY after your server verified the payment with PayWay.

Flow in the app: order is created as pending -> create -> QR / checkout link shown -> app polls
status every 3 s -> on "paid" the order becomes Paid, an invoice number is assigned and the PDF
invoice becomes available. Failed/cancelled never produce an invoice and the user can retry.
If PAYMENT_BACKEND_URL is empty the ABA screen only offers a clearly-labelled local demo.
Note: whether your existing "ABA simulator" phone app can complete PayWay sandbox payments is
not something this project can determine; test with the sandbox QR/checkout PayWay provides.
