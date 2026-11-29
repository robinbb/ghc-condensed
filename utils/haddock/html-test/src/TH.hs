{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell #-}

module TH where

import Prelude

import Language.Haskell.TH

decl :: Q [Dec]
decl = [d| f x = x|]
