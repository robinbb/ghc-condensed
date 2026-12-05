{-# LANGUAGE TemplateHaskell #-}

module T19709a where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

$( let _levid :: forall (r :: RuntimeRep) (a :: TYPE r). a -> a
       _levid x = x
   in return [] )
