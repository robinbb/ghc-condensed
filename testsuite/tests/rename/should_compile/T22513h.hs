module T22513h where

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import Prelude (id)  -- in scope on purpose: the warning below is about it

class C a where
    f :: a -> Bool

instance C (Maybe id) where
    f (Just _) = True
    f Nothing = False
_x = id  -- the import above is the test; an unused import is an error
