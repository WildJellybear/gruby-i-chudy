class_name Utils
extends RefCounted

## Verifies if script inherits from base
static func inherits(script: Script, base: Script) -> bool:
	while script:
		if script == base:
			return true
		script = script.get_base_script()
	return false
