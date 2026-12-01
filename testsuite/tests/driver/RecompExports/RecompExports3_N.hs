module RecompExports3_N where
import RecompExports3_M (T(..))

data Q = Quux

x :: Q
x = Quux

-- an unused import is an error: an imported name is used once
_u = Foo
