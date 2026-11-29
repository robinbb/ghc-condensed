{-# LANGUAGE TemplateHaskell #-}

module TH_EmptyLamCases where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

f = $( lamCasesE [] )