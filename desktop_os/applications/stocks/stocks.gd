extends Application

@onready var balance_label: Label = $BalanceTitle/Balance
@onready var index_a: StockIndex = $IndexAContainer/IndexA
@onready var index_b: StockIndex = $IndexBContainer/IndexB
@onready var index_c: StockIndex = $IndexCContainer/IndexC
@onready var buy_button: Button = $BuyButton
@onready var sell_button: Button = $SellButton
@onready var spin_box: SpinBox = $SpinBox
@onready var stock_balance: Label = $StockBalanceTitle/Balance
@onready var approximately: Label = $Approximately
@onready var coin_balance: Label = $StockBalanceTitle/CoinBalance
@onready var sell_all_button: Button = $SellAllButton
@onready var cha_ching: AudioStreamPlayer = $ChaChing

var player : Player
var current_index_displayed : StockIndex

func _ready() -> void:
	current_index_displayed = index_a
	if Global.level and Global.level.player:
		player = Global.level.player
	buy_button.pressed.connect(buy_stock)
	sell_button.pressed.connect(sell_stock)
	sell_all_button.pressed.connect(sell_all_stock)

func _process(delta) -> void:
	if player:
		balance_label.text = "ü" + str(player.balance)
		stock_balance.text = "%.2f" % current_index_displayed.player_holds
		buy_button.disabled = player.balance < spin_box.value
		sell_button.disabled = current_index_displayed.player_holds < float(spin_box.value) / current_index_displayed.current_price
	approximately.text = "≈" + "%.2f" % (float(spin_box.value) / current_index_displayed.current_price) +  " Units " + current_index_displayed.index_char
	if current_index_displayed.player_holds > 0:
		if current_index_displayed.last_bought_at < current_index_displayed.current_price:
			coin_balance.modulate = Color.LIGHT_GREEN
			current_index_displayed.modulate = Color.LIGHT_GREEN
			coin_balance.text = "▲ ü" + str(int(current_index_displayed.player_holds * current_index_displayed.current_price))
		elif current_index_displayed.last_bought_at > current_index_displayed.current_price:
			coin_balance.modulate = Color.LIGHT_CORAL
			current_index_displayed.modulate = Color.LIGHT_CORAL
			coin_balance.text = "▼ ü" + str(int(current_index_displayed.player_holds * current_index_displayed.current_price))
	else:
		coin_balance.modulate = Color.LIGHT_BLUE
		current_index_displayed.modulate = Color.LIGHT_BLUE
		coin_balance.text = "■ ü0"
func buy_stock() -> void:
	player.balance -= int(spin_box.value)
	current_index_displayed.last_bought_at = current_index_displayed.current_price
	current_index_displayed.add_player_holds(float(spin_box.value) / current_index_displayed.current_price)
	
func sell_stock() -> void:
	player.balance += int(spin_box.value)
	current_index_displayed.sub_player_holds(float(spin_box.value) / current_index_displayed.current_price)
	cha_ching.play()

func sell_all_stock() -> void:
	player.balance += int(current_index_displayed.player_holds * current_index_displayed.current_price)
	current_index_displayed.set_player_holds(0)
	cha_ching.play()
