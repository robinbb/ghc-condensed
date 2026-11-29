{-# LANGUAGE TemplateHaskellQuotes #-}
module FatQuote where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

a :: Q Exp
a = [| () |]


