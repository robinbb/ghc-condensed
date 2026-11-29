{-# LANGUAGE StandaloneDeriving #-}
module Bug where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a = MkT
deriving instance forall {a}. Show (T a)
