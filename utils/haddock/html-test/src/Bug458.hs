{-# LANGUAGE Haskell2010 #-}
module Bug458 where

import Prelude

-- | See the defn of @'⊆'@.
(⊆) :: () -> () -> ()
_ ⊆ _ = ()

