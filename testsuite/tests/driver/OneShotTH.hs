{-# LANGUAGE TemplateHaskell #-}
module OneShotTH where

import System.IO (print)

main = $([| print () |])
