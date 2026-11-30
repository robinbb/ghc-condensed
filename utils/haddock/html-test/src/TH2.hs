{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell #-}

module TH2 where

import GHC.Records (getField)

import Prelude

import TH

$( decl )
