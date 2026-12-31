{-# LANGUAGE TemplateHaskell #-}

module T11342b where

import Prelude

type X = $( [t| 'x' :: Char |] )
