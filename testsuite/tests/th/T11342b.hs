{-# LANGUAGE TemplateHaskell #-}

module T11342b where

import Data.Char (Char)

type X = $( [t| 'x' :: Char |] )
