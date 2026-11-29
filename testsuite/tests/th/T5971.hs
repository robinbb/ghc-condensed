{-# LANGUAGE TemplateHaskell #-}
module T5971 where

import Control.Monad (Monad((>>=)))

import Language.Haskell.TH

_ = $(newName "x" >>= varE)
