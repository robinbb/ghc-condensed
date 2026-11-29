{-# LANGUAGE TemplateHaskell #-}
module T8577 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

import T8577a

foo2 :: A Bool
foo2 = $$(y)

