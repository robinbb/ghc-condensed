{-# LANGUAGE Haskell2010 #-}
-- Test #2114 (error message)

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = forall a. MkT a

