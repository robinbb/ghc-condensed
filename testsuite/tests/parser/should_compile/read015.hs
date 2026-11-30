-- !!! Testing whether the parser likes empty declarations..
module ShouldCompile where { import Prelude (fromInteger);;;;;x=let{;;;;;y=2;;;;}in y;;;;;}
