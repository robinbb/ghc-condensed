{-# LANGUAGE TemplateHaskell #-}
module T5795 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

ty :: Q Type
ty = [t| Int |]

f :: $ty
f = undefined
