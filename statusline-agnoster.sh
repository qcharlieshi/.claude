#!/bin/bash

# Agnoster-style status line for Claude Code
# Powerline separators and color blocks matching Agnoster theme

# Read JSON input
INPUT=$(cat)

# Powerline separators
SEP_RIGHT=""
SEP_LEFT=""

# ANSI color codes (using printf for proper rendering)
# Agnoster colors: black background with bright colors
C_RESET="\033[0m"
C_BLACK_BG="\033[48;5;0m"
C_BLUE_BG="\033[48;5;33m"
C_BLUE_FG="\033[38;5;33m"
C_CYAN_BG="\033[48;5;37m"
C_CYAN_FG="\033[38;5;37m"
C_GREEN_BG="\033[48;5;64m"
C_GREEN_FG="\033[38;5;64m"
C_YELLOW_BG="\033[48;5;136m"
C_YELLOW_FG="\033[38;5;136m"
C_MAGENTA_BG="\033[48;5;125m"
C_MAGENTA_FG="\033[38;5;125m"
C_ORANGE_BG="\033[48;5;166m"
C_ORANGE_FG="\033[38;5;166m"
C_PURPLE_BG="\033[48;5;61m"
C_PURPLE_FG="\033[38;5;61m"
C_WHITE_FG="\033[38;5;15m"
C_GREY_FG="\033[38;5;245m"

# Extract data from JSON
MODEL_NAME=$(echo "$INPUT" | jq -r '.model.display_name // "Claude"')
CWD=$(echo "$INPUT" | jq -r '.workspace.current_dir // ""')
PROJECT_DIR=$(echo "$INPUT" | jq -r '.workspace.project_dir // ""')
OUTPUT_STYLE=$(echo "$INPUT" | jq -r '.output_style.name // ""')
CONTEXT_USED=$(echo "$INPUT" | jq -r '.context_window.used_percentage // empty')
TRANSCRIPT_PATH=$(echo "$INPUT" | jq -r '.transcript_path // ""')

# Get user and hostname
USER=$(whoami)
HOST=$(hostname -s)

# Get conversation title and turn count from transcript
CONV_TITLE=""
TURN_COUNT=0
if [ -n "$TRANSCRIPT_PATH" ] && [ -f "$TRANSCRIPT_PATH" ]; then
    # Extract title from first line of transcript (usually contains the title)
    CONV_TITLE=$(head -n 1 "$TRANSCRIPT_PATH" | sed 's/^# //' | sed 's/^## //' || echo "")
    # Count turns by counting the number of "Human:" and "Assistant:" occurrences
    TURN_COUNT=$(grep -c "^Human:\|^Assistant:" "$TRANSCRIPT_PATH" 2>/dev/null || echo "0")
    # Divide by 2 to get number of conversation turns (each turn has both human and assistant)
    TURN_COUNT=$((TURN_COUNT / 2))
fi

# Build status line with powerline blocks
STATUS=""

# Block 1: User@Host (Blue background)
STATUS+=$(printf "${C_BLUE_BG}${C_WHITE_FG} ${USER}@${HOST} ")
STATUS+=$(printf "${C_RESET}${C_BLUE_FG}${SEP_RIGHT}${C_RESET} ")

# Block 2: Current directory (Cyan background)
if [ -n "$CWD" ]; then
    # Show relative path if inside project, otherwise show basename
    if [ -n "$PROJECT_DIR" ] && [[ "$CWD" == "$PROJECT_DIR"* ]]; then
        REL_PATH="${CWD#$PROJECT_DIR}"
        if [ -z "$REL_PATH" ]; then
            DIR_DISPLAY="$(basename "$PROJECT_DIR")"
        else
            DIR_DISPLAY="$(basename "$PROJECT_DIR")${REL_PATH}"
        fi
    else
        DIR_DISPLAY="$CWD"
    fi

    STATUS+=$(printf "${C_CYAN_BG}${C_WHITE_FG} ${DIR_DISPLAY} ")
    STATUS+=$(printf "${C_RESET}${C_CYAN_FG}${SEP_RIGHT}${C_RESET} ")
fi

# Block 3: Git info (Green/Yellow background based on status)
if [ -n "$CWD" ] && cd "$CWD" 2>/dev/null; then
    if git rev-parse --git-dir > /dev/null 2>&1; then
        BRANCH=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)

        # Check git status (skip locks for performance)
        GIT_STATUS=$(git --no-optional-locks status --porcelain 2>/dev/null)

        # Determine if repo is clean or dirty
        if [ -z "$GIT_STATUS" ]; then
            # Clean repo - green
            STATUS+=$(printf "${C_GREEN_BG}${C_WHITE_FG}  ${BRANCH} ")
            STATUS+=$(printf "${C_RESET}${C_GREEN_FG}${SEP_RIGHT}${C_RESET} ")
        else
            # Dirty repo - yellow with indicators
            INDICATORS=""

            # Check for various git states
            if echo "$GIT_STATUS" | grep -q "^??"; then
                INDICATORS+="●" # Untracked files
            fi
            if echo "$GIT_STATUS" | grep -q "^.[MD]"; then
                INDICATORS+="✚" # Unstaged changes
            fi
            if echo "$GIT_STATUS" | grep -q "^[MARC]"; then
                INDICATORS+="✔" # Staged changes
            fi

            STATUS+=$(printf "${C_YELLOW_BG}${C_WHITE_FG}  ${BRANCH} ${INDICATORS} ")
            STATUS+=$(printf "${C_RESET}${C_YELLOW_FG}${SEP_RIGHT}${C_RESET} ")
        fi
    fi
fi

# Block 4: Model name (Magenta background)
if [ -n "$MODEL_NAME" ]; then
    STATUS+=$(printf "${C_MAGENTA_BG}${C_WHITE_FG}  ${MODEL_NAME} ")
    STATUS+=$(printf "${C_RESET}${C_MAGENTA_FG}${SEP_RIGHT}${C_RESET} ")
fi

# Block 5: Context usage (Orange background, color-coded by usage level)
if [ -n "$CONTEXT_USED" ]; then
    # Round to integer for display
    CONTEXT_INT=$(printf "%.0f" "$CONTEXT_USED")

    # Choose color based on usage level
    if (( $(echo "$CONTEXT_USED < 50" | bc -l) )); then
        # Low usage - green
        STATUS+=$(printf "${C_GREEN_BG}${C_WHITE_FG} 󰍛 ${CONTEXT_INT}%% ")
        STATUS+=$(printf "${C_RESET}${C_GREEN_FG}${SEP_RIGHT}${C_RESET} ")
    elif (( $(echo "$CONTEXT_USED < 80" | bc -l) )); then
        # Medium usage - orange
        STATUS+=$(printf "${C_ORANGE_BG}${C_WHITE_FG} 󰍛 ${CONTEXT_INT}%% ")
        STATUS+=$(printf "${C_RESET}${C_ORANGE_FG}${SEP_RIGHT}${C_RESET} ")
    else
        # High usage - yellow/warning
        STATUS+=$(printf "${C_YELLOW_BG}${C_WHITE_FG} 󰍛 ${CONTEXT_INT}%% ")
        STATUS+=$(printf "${C_RESET}${C_YELLOW_FG}${SEP_RIGHT}${C_RESET} ")
    fi
fi

# Block 6: Turn count (Purple background)
if [ "$TURN_COUNT" -gt 0 ]; then
    STATUS+=$(printf "${C_PURPLE_BG}${C_WHITE_FG} 󰆍 ${TURN_COUNT} ")
    STATUS+=$(printf "${C_RESET}${C_PURPLE_FG}${SEP_RIGHT}${C_RESET} ")
fi

# Block 7: Conversation title (Grey, no background)
if [ -n "$CONV_TITLE" ]; then
    # Truncate title if too long (max 40 chars)
    TITLE_DISPLAY="$CONV_TITLE"
    if [ ${#TITLE_DISPLAY} -gt 40 ]; then
        TITLE_DISPLAY="${TITLE_DISPLAY:0:37}..."
    fi
    STATUS+=$(printf "${C_GREY_FG}\"${TITLE_DISPLAY}\"${C_RESET} ")
fi

# Block 8: Output style (if not default)
if [ -n "$OUTPUT_STYLE" ] && [ "$OUTPUT_STYLE" != "default" ]; then
    STATUS+=$(printf "${C_GREY_FG}[${OUTPUT_STYLE}]${C_RESET}")
fi

# Output the status line
printf "$STATUS"
