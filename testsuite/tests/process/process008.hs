{-# OPTIONS -cpp #-}
import Prelude
import System.Cmd

-- echo can't be run outside of the shell in MSYS, hence:
test = rawSystem "sh" ["-c","echo testing"]

main = test >> test >> return ()
