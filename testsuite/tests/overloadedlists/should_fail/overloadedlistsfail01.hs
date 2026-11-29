{-# LANGUAGE OverloadedLists #-}

-- This will fail because there is no type defaulting implemented as of yet.

import System.IO (print)
main = print [1]
