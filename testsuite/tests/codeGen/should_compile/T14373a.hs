module T14373a where
import Prelude (error)

data BigFam = A | B | C | D | E | F | G | H | I | J | K | L | M | N | O | P

{-# NOINLINE lateSwitch #-}
lateSwitch P = "Cool"
lateSwitch _ = error "lateSwitch: unexpected argument"
