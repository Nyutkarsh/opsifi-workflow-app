# Workflow Create Task Implementation

## Overview

Added workflow functionality to the create task screen, allowing users to create tasks assigned to workflows instead of individual users or groups.

## Changes Made

### 1. New Model Created

**File:** `/lib/model/response/workflow/workflow_list_model.dart`

- Created `WorkflowListModel` to parse workflow list API response
- Includes nested models: `WorkflowData`, `WorkflowItem`, `WorkflowFlow`, `WorkflowStepItem`, `WorkflowMeta`
- Handles workflow metadata including workflow steps with team/facility assignments

### 2. Endpoints Updated

**File:** `/lib/service/endpoints.dart`

- Added: `static const String workflowList = "${baseUrl}workflow/list";`

### 3. Controller Updates

**File:** `/lib/controller/create_task/create_task_controller.dart`

#### New Imports

- Added `workflow_list_model.dart` import

#### New Observables

- `RxBool isLoadingWorkflows = false.obs;` - Loading state for workflow list
- `Rxn<WorkflowListModel> workflowList = Rxn();` - Workflow list data
- `Rxn<WorkflowItem> selectedWorkflow = Rxn();` - Currently selected workflow

#### New Methods

- `getWorkflowList()` - Fetches workflow list from API `/workflow/list?page=1&pageSize=1000`

#### Updated Methods

- `validateForm()` - Added validation for workflow mode
  - Checks if workflow is selected when in workflow mode
  - Skips team member/group validation in workflow mode
- `createTask()` - Updated request body preparation
  - When `assigneeType == 'Workflow'`:
    - Sets `"task_assignee_type": "workflow"`
    - Sets `"workflow_id": selectedWorkflow.id`
    - Omits `manager_id`, `user_id`, `group_id`, `interval`, etc.
  - Workflow mode only sends essential task fields plus workflow_id

### 4. UI Updates

**File:** `/lib/view/page/task_detail/create_task_screen.dart`

#### New Radio Buttons Section

- Added "Task Assignee Type" section with radio buttons:
  - **User** (default)
  - **Workflow**
- When Workflow is selected:
  - Sets task type to 'UN-ROUTINE' (irregular)
  - Sets `isRepeatableTask` to false
  - Calls `getWorkflowList()` to load workflows

#### New Workflow Dropdown

- Shown only when "Workflow" radio is selected
- Displays loading state while fetching workflows
- Filters workflows to show only active ones (`status == 1`)
- Shows workflow name in dropdown
- Stores selected workflow in `controller.selectedWorkflow`

#### Conditional Rendering

All these sections are hidden when "Workflow" is selected:

1. **Team Member** section with multi-select dialog
2. **Group** section with multi-select dialog
3. **Make this task a Routine Task** checkbox
4. **Interval** dropdown and related fields (Monthly dates, Yearly dates, Custom interval)
5. **Task repeatable within a day** checkbox

When workflow is selected, user only sees:

- Task Assignee Type (User/Workflow radio)
- Workflow dropdown
- Title
- Description
- Start Date & End Date
- Start Time & Submit Time
- Priority
- Attachment

## API Integration

### Get Workflow List

**Endpoint:** `GET /workflow/list?page=1&pageSize=1000`

**Response Structure:**

```json
{
  "status": 200,
  "responseCode": 1,
  "success": true,
  "message": "Data fetched successfully",
  "data": {
    "data": [
      {
        "id": 8,
        "workflow_name": "Task For",
        "status": 1,
        "flow": {
          "workflowSteps": [
            {
              "workflow_type": "team",
              "team_id": "24"
            }
          ]
        }
      }
    ],
    "meta": {
      "page": 1,
      "pageSize": 1000,
      "total": 5,
      "totalPages": 1
    }
  }
}
```

### Create Task with Workflow

**Endpoint:** `POST /task/create-task`

**Request Body (Workflow Mode):**

```json
{
  "task_name": "Task Title",
  "task_discription": "Task Description",
  "date": "2026-01-15",
  "task_type": "irregular",
  "end_date": "2026-01-22",
  "priority": 1,
  "location_status": false,
  "task_assignee_type": "workflow",
  "workflow_id": "8",
  "isRepeatable": false,
  "to_time": "23:59:00",
  "from_time": "00:00:00"
}
```

**Key Differences from User Mode:**

- `task_assignee_type`: "workflow" (instead of "user" or "facility")
- `workflow_id`: Selected workflow's ID
- Omits: `manager_id`, `user_id`, `group_id`, `interval`, `monthly_dates`, `yearly_dates`, `task_for`

## User Flow

1. User opens Create Task screen
2. Default selection is "User" mode (existing behavior)
3. User can select "Workflow" radio button
4. When Workflow is selected:
   - Task type automatically changes to "UN-ROUTINE" (irregular)
   - Team Member and Group fields are hidden
   - Workflow dropdown appears
   - Workflow list is loaded from API
   - "Task repeatable within a day" checkbox is hidden
5. User selects a workflow from dropdown
6. User fills in required fields (title, description, dates, priority)
7. On submit, task is created with workflow assignment

## Benefits

1. **Simplified UI**: Workflow mode hides irrelevant fields, reducing complexity
2. **Automatic Defaults**: Task type automatically set to irregular for workflows
3. **Validation**: Ensures workflow is selected before submission
4. **Clean API Integration**: Sends only required fields for workflow tasks
5. **User-Friendly**: Clear radio buttons make it easy to switch between modes

## Testing Checklist

- [ ] Workflow list loads correctly from API
- [ ] Only active workflows (status=1) appear in dropdown
- [ ] Selecting workflow stores correct workflow ID
- [ ] Team Member section hides when Workflow is selected
- [ ] Group section hides when Workflow is selected
- [ ] Routine task checkbox hides when Workflow is selected
- [ ] Task repeatable checkbox hides when Workflow is selected
- [ ] Task type defaults to UN-ROUTINE when Workflow is selected
- [ ] Validation requires workflow selection in workflow mode
- [ ] Create task API sends correct workflow_id
- [ ] Create task API sends task_assignee_type: "workflow"
- [ ] Switching from Workflow back to User shows hidden fields
- [ ] Can successfully create workflow task
- [ ] Created workflow task appears in task list with workflow indicator
