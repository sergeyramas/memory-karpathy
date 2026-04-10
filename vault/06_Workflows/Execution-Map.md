# Execution Map

## eBay Order Flow
1. New order ingest
2. Sheet insert (GE1/eBay_Operations)
3. Buyer acknowledgment
4. Supplier precheck
5. Approval gate
6. Purchase
7. Finance reconcile (Sell=Order earnings)
8. Tracking + follow-up

## Delivery Rule
`Delivered` only when supplier-delivered + eBay-delivered both true.
