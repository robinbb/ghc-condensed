{-# LANGUAGE TemplateHaskell #-}

module T7484 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$( return [ ValD (VarP (mkName "a ")) (NormalB (LitE (IntegerL 5))) [] ] )
