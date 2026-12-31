{-# OPTIONS_GHC -ddump-rn -ddump-splices #-}
{-# LANGUAGE TemplateHaskell #-}
module T7532 where

import Prelude

import T7532a

instance C Bool where
  data D Bool = MkD

$(bang')
