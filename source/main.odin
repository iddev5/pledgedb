package main

import "core:fmt"
import "core:time"
import "core:encoding/uuid"

// Collection of accounts
Ledger :: struct {

}

// Chronological record of transactions
Journal :: struct {

}

Owner :: struct {
  id: uuid.Identifier,
  name: string,
}

owners: [dynamic]Owner

new_owner :: proc (name: string) -> Owner {
  own: Owner
  own.id = generate_uuid()
  own.name = name
  append(&owners, own)

  return own
}

Amount :: i64

Currency :: enum u32 {
  inr,
  usd,
}

Account_Type :: enum u32 {
  savings,
  current,
}

Account :: struct {
  id: uuid.Identifier,
  currency: Currency,
  account_type: Account_Type,
  owner_id: uuid.Identifier,
}

accounts: [dynamic]Account

new_account :: proc (
  owner_id: uuid.Identifier,
  account_type: Account_Type = .savings,
  currency: Currency = .inr) -> Account
{
  acc: Account
  acc.id = generate_uuid()
  acc.currency = currency
  acc.account_type = account_type
  acc.owner_id = owner_id

  append(&accounts, acc)
  return acc
}

account_total_balance :: proc (account_id: uuid.Identifier) -> Amount {
  balance: Amount = 0
  for entry in entries {
    if entry.account_id == account_id {
      balance += entry.amount
    }
  }
  return balance
}

transactions: [dynamic]Transaction

Transaction_Status :: enum u32 {
  pending,
  posted,
  reversed
}

// Financial events recorded in the system (has 2 or more entries)
// Each transaction must affect atleast 2 accounts
// Total debit = Total credit
// Maintains the accounting equation: Assets = Liabilities + Equity
Transaction :: struct {
  id: uuid.Identifier,
  status: Transaction_Status,
  created_at: time.Time,
}

new_transaction :: proc (
    account1, account2: uuid.Identifier,
    amount: Amount,
    currency: Currency = .inr,
) -> Transaction {
  tr: Transaction
  tr.id = generate_uuid()
  tr.status = .pending
  tr.created_at = time.now()

  new_entry(tr.id, account1, -amount, currency)
  new_entry(tr.id, account2, amount, currency)

  tr.status = .posted

  append(&transactions, tr)
  return tr
}

// Individual credit or debit card records within a transaction
Entry :: struct {
  id: uuid.Identifier,
  transaction_id: uuid.Identifier,
  account_id: uuid.Identifier,
  amount: Amount,
  currency: Currency,
}

entries: [dynamic]Entry

new_entry :: proc (
  transaction_id: uuid.Identifier,
  account_id: uuid.Identifier,
  amount: Amount,
  currency: Currency = .inr) -> Entry
{
  entry: Entry
  entry.id = generate_uuid()
  entry.transaction_id = transaction_id
  entry.account_id = account_id
  entry.amount = amount
  entry.currency = currency

  append(&entries, entry)
  return entry
}

print_entry :: proc (entry: Entry) {
  fmt.println(entry)
}

print_entries :: proc () {
  for entry in entries {
    print_entry(entry)
  }
}

main :: proc () {
  ac1 := new_account(new_owner("Bank").id)
  ac2 := new_account(new_owner("Customer").id)

  new_transaction(ac1.id, ac2.id, 967)
  new_transaction(ac1.id, ac2.id, 33)
  new_transaction(ac2.id, ac1.id, 20)

  fmt.println(transactions)
  fmt.println(entries)

  /* print_entries() */

  fmt.println("ac1: ", account_total_balance(ac1.id))
  fmt.println("ac2: ", account_total_balance(ac2.id))
}

generate_uuid :: proc () -> uuid.Identifier {
  return uuid.generate_v7()
}
