{-# LANGUAGE TemplateHaskell #-}

module TH_cvt_SumAltArityExceeded where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [ValD (VarP (mkName "x"))
    (NormalB (UnboxedSumE (LitE (IntegerL 1)) 3 2)) []])
