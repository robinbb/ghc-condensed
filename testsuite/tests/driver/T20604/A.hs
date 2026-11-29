{-# LANGUAGE TemplateHaskell #-}
module A where

import Data.Bool (Bool(True))

x = $([| True |])
