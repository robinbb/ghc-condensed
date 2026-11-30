{-# LANGUAGE TemplateHaskell, PatternSynonyms #-}

module T8759 where

import Control.Monad ((>>), (>>=))

import Control.Monad (Monad(return))
import Text.Show (Show(show))

import Language.Haskell.TH

pattern P = ()

$( do info <- reify 'P
      reportWarning (show info)
      return [] )
