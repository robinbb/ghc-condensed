
module T5798 where

import Prelude

data Proxy t = ProxyC

test :: Proxy '[Int, Bool]
test = ProxyC
