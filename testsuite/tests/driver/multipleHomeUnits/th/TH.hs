{-# LANGUAGE TemplateHaskell #-}
module TH where

import Prelude

import Language.Haskell.TH.Syntax

th = $(makeRelativeToProject "data" >>= runIO . readFile >> [| () |])
