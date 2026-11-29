{-# LANGUAGE PatternSynonyms, ExistentialQuantification #-}
module ExQuant where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Showable = forall a . Show a => Showable a

pattern Nasty{a} = Showable a

qux = a (Showable True)

foo = (Showable ()) { a = True }
