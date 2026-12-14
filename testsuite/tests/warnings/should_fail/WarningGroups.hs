{-# OPTIONS_GHC -Wwarn=everything -Wall -Wno-compat -Werror=all #-}
module WarningGroups () where

unused = let _useless = () in ()
