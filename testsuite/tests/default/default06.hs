{-# LANGUAGE NamedDefaults #-}

import Prelude
default Show (Double, Int, String, ())
default Num (Double)

main = print 4
