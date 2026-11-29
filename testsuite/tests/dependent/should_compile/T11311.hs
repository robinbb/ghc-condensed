module T11311 where

import Data.Function (id)
import System.IO (print)
import Prelude (seq, undefined)

import Data.Kind

foo :: ()
foo = (id :: Type -> Type) undefined `seq` ()

main = print foo
