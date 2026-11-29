module KindVType where

import Data.Maybe (Maybe)
import Data.Int (Int)

-- test printing of "type" in output, not "kind"

import Data.Proxy

foo :: Proxy Maybe
foo = (Proxy :: Proxy Int)
