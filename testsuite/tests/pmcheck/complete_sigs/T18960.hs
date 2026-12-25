{-# OPTIONS_GHC -fforce-recomp #-}
{-# LANGUAGE PatternSynonyms #-}

module T18960 where

pattern P :: a -> a
pattern P x = x

foo :: ()
foo = case () of
    P _ -> ()

