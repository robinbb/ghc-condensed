{-# LANGUAGE ImplicitParams #-}
module IPKind where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- An implicit parameter is not a kind.
data T (a :: (?x :: Int)) = MkT
