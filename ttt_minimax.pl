% ==========================================
% Tic-Tac-Toe Minimax (Starter)
% Board: list of 9 cells, each x/o/e
% Max player: x
% Min player: o
% ==========================================

:- dynamic(expanded/1).

% ---------- instrumentation ----------
clear_count :- retractall(expanded(_)), assertz(expanded(0)).
inc_count   :- retract(expanded(N)), N1 is N+1, assertz(expanded(N1)).
get_count(N):- expanded(N).

% ---------- helpers ----------
other(x,o).
other(o,x).

% pretty print (optional)
print_board([A,B,C,D,E,F,G,H,I]) :-

    format("~w ~w ~w~n~w ~w ~w~n~w ~w ~w~n", [A,B,C,D,E,F,G,H,I]).

% win(+Board, +Player) using 0-based indices
win(Board, Player) :-
    winning_line(A,B,C),
    nth0(A, Board, Player),
    nth0(B, Board, Player),
    nth0(C, Board, Player).

winning_line(0,1,2).
winning_line(3,4,5).
winning_line(6,7,8).
winning_line(0,3,6).
winning_line(1,4,7).
winning_line(2,5,8).
winning_line(0,4,8).
winning_line(2,4,6).

% full(+Board)
full(Board) :- \+ member(e, Board).

% ---------- TODO A1: move/3 and helpers----------
    cell(x).
    cell(o).
    cell(e).
    board([A,B,C,D,E,F,G,H,I]) :-
        cell(A), cell(B), cell(C),
        cell(D), cell(E), cell(F),
        cell(G), cell(H), cell(I).

empty_position(Board, Index) :-
        nth0(Index, Board, e).

replace([_|T], 0, X, [X|T]).
replace([H|T], I, X, [H|R]) :-
    I > 0,
    I1 is I - 1,
    replace(T, I1, X, R).

% playermove(Board, Player, NextBoard) holds if NextBoard results from placing Player in an empty cell.
playermove(Board, Player, NextBoard) :-
    empty_position(Board, Index),
    replace(Board, Index, Player, NextBoard).
% ---------- TODO A2: terminal/1 and utility/2 and helpers ----------
terminal(Board) :-
    win(Board, x).
terminal(Board) :-
    win(Board, o).
terminal(Board) :-
    \+ member(e, Board).

win(Board, Player) :-
    winning_line(A,B,C),
    nth0(A, Board,Player),
    nth0(B, Board,Player),
    nth0(C, Board,Player),

% Winning lines
    winning_line(0,1,2).
    winning_line(3,4,5).
    winning_line(6,7,8).

    winning_line(0,3,6).
    winning_line(1,4,7).
    winning_line(2,5,8).

    winning_line(0,4,8).
    winning_line(2,4,6).

utility(Board, 1) :-
    win(Board, x), !.
utility(Board, -1) :-
    win(Board, o), !.
utility(Board, 0) :-
    \+ win(Board, x),
    \+ win(Board, o).

% ---------- minimax ----------
% minimax_value(+Board, +Player, -Value)
minimax_value(Board, Player, Value) :-
    inc_count,
    ( terminal(Board) ->
        utility(Board, Value)
    ; Player == x ->
        % Max node: take maximum over children
        findall(V,
                ( playermove(Board, Player, B2),
                  other(Player, P2),
                  minimax_value(B2, P2, V)
                ),
                Vs),
        max_list(Vs, Value)
    ; % Min node: take minimum over children
        findall(V,
                ( playermove(Board, Player, B2),
                  other(Player, P2),
                  minimax_value(B2, P2, V)
                ),
                Vs),
        min_list(Vs, Value)
    ).

% ---------- TODO A4: best_move/4 ----------
% choose successor with best minimax value for Player
best_move(Board, Player, BestBoard, BestValue) :-
    findall((V,B2),
            ( playermove(Board, Player, B2),
              other(Player, P2),
              minimax_value(B2, P2, V)
            ),
            VsBs),
    ( Player == x ->
        % Max player: choose maximum value
        max_member((BestValue, BestBoard), VsBs);
        
        % Min player: choose minimum value
        min_member((BestValue, BestBoard), VsBs)
    ).