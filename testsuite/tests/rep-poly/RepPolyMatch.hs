{-# LANGUAGE EmptyCase #-}

module RepPolyMatch where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

match :: forall rep (a :: TYPE rep). a -> ()
match = \ case {}
