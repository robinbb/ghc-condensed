{-# OPTIONS_GHC -Wwarn=everything -fwarn-all -fno-warn-compat -Werror=all #-}
module WarningGroups () where

unused = let _useless = () in ()
