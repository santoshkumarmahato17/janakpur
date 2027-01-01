extends Node
## Persistent Player Currency Manager (Phase 22 Autoload).
## Tracks NPR balance, validates transactions, prevents negative balances.

signal balance_changed(new_balance: int)

const STARTING_BALANCE: int = 500

var balance: int = STARTING_BALANCE

func reset_balance() -> void:
	balance = STARTING_BALANCE
	balance_changed.emit(balance)

func set_balance(val: int) -> void:
	balance = maxi(0, val)
	balance_changed.emit(balance)

func can_afford(amount: int) -> bool:
	return amount > 0 and balance >= amount

func add_currency(amount: int) -> bool:
	if amount <= 0:
		return false
	balance += amount
	balance_changed.emit(balance)
	return true

func spend_currency(amount: int) -> bool:
	if amount <= 0 or balance < amount:
		return false
	balance -= amount
	balance_changed.emit(balance)
	return true

func get_formatted_balance() -> String:
	return "Rs. %d" % balance
