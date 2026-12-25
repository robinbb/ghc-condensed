{-# OPTIONS_GHC -fforce-recomp #-}
{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE ViewPatterns #-}

module T19475 where
import Data.Bool (Bool(True))
class C f where
  foo :: f a -> Bool
pattern P :: C f => f a
pattern P <- (foo -> True)
{-# COMPLETE P #-}

class D f where
  bar :: f a -> Bool
pattern Q :: D f => f a
pattern Q <- (bar -> True)

g :: D f => f a -> ()
g Q = () -- Warning should not suggest P!
