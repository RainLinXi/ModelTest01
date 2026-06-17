extends Object

const CAPACITY := 32
var _buf: Array[Node2D]
var _head: int = 0
var _tail: int = 0
var _count: int = 0

func _init(size: int = CAPACITY) -> void:
	_buf.resize(size)

func push(item: Node2D) -> bool:
	if _count >= _buf.size():
		return false
	_buf[_head] = item
	_head = (_head + 1) % _buf.size()
	_count += 1
	return true

func peek() -> Node2D:
	if _count == 0:
		return null
	return _buf[_tail]

func last() -> Node2D:
	if _count == 0:
		return null
	var idx := (_head - 1 + _buf.size()) % _buf.size()
	return _buf[idx]

func pop() -> Node2D:
	if _count == 0:
		return null
	var v := _buf[_tail]
	_tail = (_tail + 1) % _buf.size()
	_count -= 1
	return v

func at(i: int) -> Node2D:
	if i < 0 or i >= _count:
		return null
	return _buf[(_tail + i) % _buf.size()]

func size() -> int:
	return _count

func is_empty() -> bool:
	return _count == 0

func is_full() -> bool:
	return _count >= _buf.size()

func clear() -> void:
	_head = 0
	_tail = 0
	_count = 0
