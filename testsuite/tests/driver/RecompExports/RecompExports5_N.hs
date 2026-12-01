module RecompExports5_N where
import RecompExports5_M (foo)

-- an unused import is an error: the imported name is used once
_u = foo

