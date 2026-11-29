{-# LANGUAGE QuantifiedConstraints #-}
{-# LANGUAGE MonoLocalBinds #-}

module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Show a => Thing a b
instance Show a => Thing a b

class (Show a => Thing a ()) => PseudoShow a b
instance PseudoShow a b

pseudoShow :: PseudoShow a () => a -> String
pseudoShow = show


{-
    [G] PseudoShow a ()
(and hence by SC)
    [G] Show a => Thing a ()
(and hence by SC)
    [G] Show a => Show a
The latter loops
-}

