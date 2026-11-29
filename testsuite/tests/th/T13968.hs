{-# LANGUAGE TemplateHaskell #-}
module T13968 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(pure [ValD (VarP 'succ) (NormalB (ConE 'True)) []])
