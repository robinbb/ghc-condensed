{-# OPTIONS_GHC -Wall -fwarn-tabs -Werror #-}

-- check that all warnings are emitted before failing due to -Werror (#1666)

-- missing type sig warning (type checker)
import System.IO (putStrLn)
main = do
        let _main = _main
	putStrLn "hello" -- tab warning (lexer)

_f [] = []
_f [] = [] -- overlapping pattern
-- incomplete pattern

