
{-# LANGUAGE TypeOperators #-}

module T4239A where

import Prelude

data (:+++) = (:+++)
            | (:---)
            | X
            | Y

(·) = undefined
