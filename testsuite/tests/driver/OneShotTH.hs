{-# LANGUAGE TemplateHaskell #-}
module OneShotTH where

import Prelude

main = $([| print () |])
