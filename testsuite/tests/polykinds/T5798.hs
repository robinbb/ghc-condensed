
module T5798 where

import Data.Bool (Bool)
import Data.Int (Int)

data Proxy t = ProxyC

test :: Proxy '[Int, Bool]
test = ProxyC
