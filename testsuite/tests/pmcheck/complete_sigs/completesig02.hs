{-# LANGUAGE PatternSynonyms #-}
{-# OPTIONS_GHC -Wall #-}
-- Foo is transparent: a match on it needs no COMPLETE pragma
module Empty where

pattern Foo :: ()
pattern Foo = ()

a :: () -> ()
a Foo = ()
