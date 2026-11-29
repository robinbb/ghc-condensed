module TH_bracket2 where

import Text.Show (Show(show))

d_show = [d| data A = A

             instance Show A  where
                 show _ = "A"
         |]
