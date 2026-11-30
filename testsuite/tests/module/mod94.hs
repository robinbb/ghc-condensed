-- !!! Correct Class import (explicit member list)
module M where
import Data.Eq ((==))
import Prelude(Eq((==),(/=)))
x = 'a' == 'b'
y = 'a' /= 'b'
