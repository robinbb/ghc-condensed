{-# OPTIONS_GHC -Werror=missing-signatures #-}
module WerrorFail where

-- this should generate a missing-signatures warning, which the -Werror= makes fatal
foo x = x
