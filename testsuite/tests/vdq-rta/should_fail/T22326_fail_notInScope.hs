{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_notInScope where

import Data.Int (Int)

x = notInScope (type Int)
