{-# OPTIONS_GHC -ddump-rn -ddump-splices #-}
{-# LANGUAGE TemplateHaskell #-}
module T7532 where

import Data.Bool (Bool)

import T7532a

instance C Bool where
  data D Bool = MkD

$(bang')
