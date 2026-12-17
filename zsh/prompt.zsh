# Load version control information
autoload -Uz vcs_info
precmd() {
	vcs_info
	AWSPROFILE=""
	if [ "$AWS_DEFAULT_PROFILE" != "default" ]; then
		AWSPROFILE="$AWS_DEFAULT_PROFILE"
	fi

	# Current GCP service account, read from the Application Default Credentials file.
	# Handles `gcloud auth application-default login --impersonate-service-account=...`
	# and service account key files. Pure zsh (no forks), so it's cheap on every prompt.
	GCPACCOUNT=""
	local adc="${GOOGLE_APPLICATION_CREDENTIALS:-$HOME/.config/gcloud/application_default_credentials.json}"
	if [[ -r "$adc" ]]; then
		local adc_json="$(<"$adc")"
		if [[ "$adc_json" =~ 'serviceAccounts/([^:"]+):generateAccessToken' ]] \
			|| [[ "$adc_json" =~ '"client_email": *"([^"]+)"' ]]; then
			# Drop the noisy suffix: sa-name@project.iam.gserviceaccount.com -> sa-name@project
			GCPACCOUNT="${match[1]%.iam.gserviceaccount.com}"
			# Hide the name of the usual account, so only "@project" shows for it.
			[[ "$GCPACCOUNT" == main-service-account@* ]] && GCPACCOUNT="@${GCPACCOUNT#*@}"
			# The space before the AWS slot already separates it from the directory/branch;
			# only add another one when AWS is also shown.
			[[ -n "$AWSPROFILE" ]] && GCPACCOUNT=" $GCPACCOUNT"
		fi
	fi
}

# Format the vcs_info_msg_0 variable
zstyle ':vcs_info:git:*' formats ' ⎇ [%b]'
setopt PROMPT_SUBST

#%n username %m hostname to the first . %d current directory %* time, %F and %f set/end foreground colour

# user@machine:cwd at timestamp gitbranch aws
# PROMPT='%F{green}%B%n@%m%f%b%F{white}:%f%F{cyan}%B%~%b%f at %F{magenta}%*%f%F{yellow}${vcs_info_msg_0_}%f %F{yellow}${AWSPROFILE}%f>'

# timestamp user@machine:cwd gitbranch aws
# PROMPT='%F{magenta}%*%f %F{green}%B%n@%m%f%b%F{white}:%f%F{cyan}%B%~%b%f%F{yellow}${vcs_info_msg_0_}%f %F{yellow}${AWSPROFILE}%f>'

# timestamp user@machine current and parent directory gitbranch aws
# Use actual username
PROMPT='%F{magenta}%D{%H:%M:%S}%f %F{green}%B%n@%m%f%b%F{white} %f%F{cyan}%B%2~%b%f%F{yellow}${vcs_info_msg_0_}%f %F{yellow}${AWSPROFILE}%f%F{208}${GCPACCOUNT}%f>'

export CLICOLOR=1
export LSCOLORS=gxfxcxdxbxegedabagacad
export EDITOR=nano;

AWS_DEFAULT_PROFILE=""
