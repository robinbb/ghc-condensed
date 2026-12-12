{-# LANGUAGE TemplateHaskell #-}

module Tb where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

f (_, $(invisP (varT (mkName "_pat"))) ) = ()
