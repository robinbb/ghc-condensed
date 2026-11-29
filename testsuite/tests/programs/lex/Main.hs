module Main where

import Data.List ((++))
import Text.Read (lex)
import Text.Show (shows)
import System.IO (interact)
import Prelude (error)

main = interact ( \ s -> shows (lex' s) "\n")
     where lex' "" = []
           lex' s = tok : lex' s' where -- [(tok,s')] = lex s
                                        (tok,s') = case lex s of
                                                    [r]   -> r
                                                    []    -> error ("Empty: " ++ s)
                                                    other -> error ("Multi: " ++ s)
