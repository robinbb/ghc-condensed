{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell #-}

module Roles4 where

import Control.Monad ((>>=))

import Data.Function (($))
import Control.Monad (Monad(return, (>>)))
import Text.Show (Show(show))

import Language.Haskell.TH
import System.IO

data Sticky a b = MkSticky (a b)

$( do roles <- reifyRoles (mkName "Sticky")
      runIO $ putStrLn (show roles) >> hFlush stdout
      return [] )
