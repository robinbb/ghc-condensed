{-# LANGUAGE TemplateHaskell #-}
module A where

import Prelude

x = $([| True |])
