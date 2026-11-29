{-# OPTIONS_GHC -Wmissing-signatures -Werror=incomplete-patterns #-}
module WerrorFail where

import Data.Maybe (Maybe(Nothing))

-- this should generate incomplete-patterns warning
foo :: Maybe a -> ()
foo Nothing = ()
