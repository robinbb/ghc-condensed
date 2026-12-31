module T22513h where

import Prelude

class C a where
    f :: a -> Bool

instance C (Maybe id) where
    f (Just _) = True
    f Nothing = False
_x = id  -- the import above is the test; an unused import is an error
