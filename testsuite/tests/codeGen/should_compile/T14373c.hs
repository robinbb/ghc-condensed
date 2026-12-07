module T14373c where

import Data.Bool (Bool(False, True))
import Prelude (error)

data BigFam = A | B | C | D | E | F | G | H | I | J | K | L | M | N | O | P

{-# NOINLINE mixedSwitch #-}
mixedSwitch A = True
mixedSwitch B = False
mixedSwitch C = False
mixedSwitch P = True
mixedSwitch _ = error "mixedSwitch: unexpected argument"
