{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_notInScope where

import Prelude

x = notInScope (type Int)
