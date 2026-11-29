{-# LANGUAGE RequiredTypeArguments #-}

module T22326_fail_app where

import Prelude  -- prelude-imports: no dump; list the names by hand

xhead = (type Maybe) undefined
xarg  = undefined (type Int)