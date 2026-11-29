{-# LANGUAGE TemplateHaskell #-}

module TH_EmptyMultiIf where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

f = $( multiIfE [] )