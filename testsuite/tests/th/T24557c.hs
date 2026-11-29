{-# LANGUAGE TemplateHaskell #-}

module Tc where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

g = do
  $(invisP (varT (mkName "pat"))) <- pure ()
  pure ()
