{-# LANGUAGE TypeApplications #-}

module ExplicitSpecificity10 where

import Prelude  -- prelude-imports: no dump; list the names by hand

newtype T = MkT { unT :: forall {a}. a -> a }

test :: T -> Bool -> Bool
test t = unT t @Bool
