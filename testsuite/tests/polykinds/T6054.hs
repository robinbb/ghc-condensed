
module T6054 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.IO (print)

import T6054a

foo = print (Proxy :: Bar '() a => Proxy a)
