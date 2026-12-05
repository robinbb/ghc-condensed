{-# OPTIONS_GHC -Wwarn=everything -fwarn-all -fno-warn-compat -Werror=unused-binds #-}
module WarningGroups () where

unused = let _useless = () in ()
