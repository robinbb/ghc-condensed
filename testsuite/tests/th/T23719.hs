{-# LANGUAGE TemplateHaskell #-}

module T23719 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH as TH

$(TH.varP (TH.mkName "forall")) = ()