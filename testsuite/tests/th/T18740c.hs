{-# LANGUAGE TemplateHaskell #-}

module T18740c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy
import Language.Haskell.TH.Syntax

[d| f (Proxy :: Proxy a) = a |] >>= addTopDecls >> return []
