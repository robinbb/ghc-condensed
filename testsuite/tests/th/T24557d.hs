{-# LANGUAGE TemplateHaskell #-}

module Td where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

-- we actually want this example to work
-- but currently invisible patterns aren't allowed
-- inside a pattern splices

f :: forall a. a -> a
f $(invisP (varT (mkName "t"))) x = x :: t
