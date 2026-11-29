{-# LANGUAGE Haskell2010 #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Derive Functor without a DeriveFunctor language pragma

data List a = Nil | Cons a (List a)
    deriving Functor
