{-# LANGUAGE TemplateHaskell #-}

module ShouldCompile where

import Control.Monad ((>>=))

import Data.Maybe (Maybe)
import Data.Bool (Bool(True))
import Control.Monad (Monad(return, (>>)))
import Text.Show (Show(show))

import Language.Haskell.TH
import Language.Haskell.TH.Syntax

$( do
     addModFinalizer (do b <- getQ; reportWarning (show (b::Maybe Bool)))
     return [] )
$( putQ True >> return [] )
