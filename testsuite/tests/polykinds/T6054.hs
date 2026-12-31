
module T6054 where

import Prelude

import T6054a

foo = print (Proxy :: Bar '() a => Proxy a)
