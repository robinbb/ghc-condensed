module Main where

import Prelude

main = interact ( \ s -> shows (lex' s) "\n")
     where lex' "" = []
           lex' s = tok : lex' s' where -- [(tok,s')] = lex s
                                        (tok,s') = case lex s of
                                                    [r]   -> r
                                                    []    -> error ("Empty: " ++ s)
                                                    _ -> error ("Multi: " ++ s)
